/// The JMdict Japanese dictionary as a local, searchable database.
///
/// [JMDict] is the entry point: initialize it once from an asset, a file or
/// the network, then [JMDict.search] it.
///
/// ```dart
/// final dictionary = JMDict();
/// await dictionary.initFromAsset(assetPath: 'assets/JMdict.gz');
/// final entries = await dictionary.search(keyword: 'kensaku', limit: 20);
/// ```
///
/// The dictionary file is the property of the
/// [Electronic Dictionary Research and Development Group](https://www.edrdg.org/)
/// and is used in conformance with the Group's
/// [licence](https://www.edrdg.org/edrdg/licence.html).
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'src/database/database.dart';
import 'src/enums.dart';
import 'src/exceptions.dart';
import 'src/import/importer.dart';
import 'src/models.dart';
import 'src/options.dart';
import 'src/search/loader.dart';
import 'src/search/query.dart';

export 'src/enums.dart';
export 'src/exceptions.dart';
export 'src/models.dart';
export 'src/options.dart';

/// Access to the JMdict dictionary stored on the device.
///
/// There is a single instance, returned by the [JMDict.new] factory. Before
/// anything can be searched, the instance has to be initialized with one of
///
/// * [initFromAsset], for a `JMdict.gz` shipped with the app,
/// * [initFromFile], for a file the app obtained by itself,
/// * [initFromNetwork], to download the current file, or
/// * [open], to use the database of an earlier run without importing.
///
/// The first three import the dictionary into a local SQLite database the
/// first time they are called and merely open that database afterwards. The
/// import runs on a background isolate and takes from several seconds to a
/// few minutes depending on the device; pass an `onProgress` callback to show
/// how far it is.
///
/// ```dart
/// final dictionary = JMDict();
/// await dictionary.initFromAsset(
///   assetPath: 'assets/JMdict.gz',
///   options: const JMDictImportOptions(languages: {SenseLanguage.eng}),
///   onProgress: (progress) => print(progress.fraction),
/// );
///
/// final entries = await dictionary.search(
///   keyword: 'tabe物',
///   filter: const JMDictFilter(commonOnly: true),
///   limit: 20,
/// );
/// ```
class JMDict {
  /// Returns the single instance of this class.
  factory JMDict() => _instance;

  JMDict._();

  static final JMDict _instance = JMDict._();

  /// The address [initFromNetwork] and [update] download the dictionary from
  /// unless another one is given.
  ///
  /// It points at the multilingual `JMdict.gz` published by the Electronic
  /// Dictionary Research and Development Group, which is regenerated daily.
  static final Uri defaultArchiveUri = Uri.parse(
    'https://www.edrdg.org/pub/Nihongo/JMdict.gz',
  );

  JMDictDatabase? _database;
  File? _file;
  JMDictInfo? _info;
  Future<void>? _opening;
  Future<void>? _importing;

  /// Whether the local database is open, i.e. one of the `init` methods or
  /// [open] has completed and [close] has not been called since.
  bool get isInitialized => _database != null;

  /// Whether a dictionary file is being imported right now.
  bool get isLoading => _importing != null;

  /// Facts about the dictionary in the local database, or `null` when the
  /// database is not open or holds no dictionary yet.
  JMDictInfo? get info => _info;

  /// The number of entries in the local database, `0` when it is not open.
  int get entryCount => _info?.entryCount ?? 0;

  /// Whether the local database is not open or holds no entry.
  bool get isEmpty => entryCount == 0;

  /// Whether the local database is open and holds at least one entry.
  bool get isNotEmpty => !isEmpty;

  /// Opens the local database without importing anything.
  ///
  /// Use it to find out whether a dictionary was imported by an earlier run
  /// (check [isNotEmpty] or [info] afterwards) before deciding how to get
  /// one. The `init` methods call it themselves.
  ///
  /// The database is the file `jm_dict.sqlite` inside [directory], which is
  /// created if needed and defaults to the application support directory of
  /// the app.
  ///
  /// Does nothing when the database is already open. Throws a [StateError]
  /// when it is open in another directory than [directory].
  Future<void> open({Directory? directory}) {
    final file = _file;
    if (file != null) {
      if (directory != null &&
          !p.equals(directory.absolute.path, file.parent.path)) {
        throw StateError(
          'JMDict is already open in ${file.parent.path}. Call close() before '
          'opening it in ${directory.path}.',
        );
      }
      return _opening ?? Future<void>.value();
    }
    return _opening = _open(directory).whenComplete(() => _opening = null);
  }

  Future<void> _open(Directory? directory) async {
    final target =
        (directory ?? await getApplicationSupportDirectory()).absolute;
    final file = File(p.join(target.path, databaseFileName));
    _file = file;
    JMDictDatabase? database;
    try {
      await target.create(recursive: true);
      database = JMDictDatabase(openInBackground(file));
      _info = await _readInfo(database);
      _database = database;
    } on Object {
      _file = null;
      await database?.close();
      rethrow;
    }
  }

  /// Initializes the dictionary from a `JMdict.gz` bundled as a Flutter
  /// asset.
  ///
  /// [assetPath] is the key of the asset as declared in `pubspec.yaml`, e.g.
  /// `assets/JMdict.gz`. It is loaded from [bundle], which defaults to
  /// [rootBundle]. Both the compressed `JMdict.gz` and the plain XML file are
  /// accepted.
  ///
  /// The file is only imported when the local database is empty or
  /// [forceUpdate] is set, in which case it replaces the current content.
  /// [options] select the part of the file to keep, [onProgress] is told how
  /// far the import is, and [directory] is where the database is stored, see
  /// [open].
  ///
  /// When an import is already running, the returned future completes
  /// together with it and nothing else happens.
  ///
  /// Throws a [JMDictException] when the asset is missing or is not a JMdict
  /// file. A failed import leaves the previous content in place.
  Future<void> initFromAsset({
    required String assetPath,
    AssetBundle? bundle,
    bool forceUpdate = false,
    JMDictImportOptions options = const JMDictImportOptions(),
    JMDictProgressCallback? onProgress,
    Directory? directory,
  }) => _init(
    directory: directory,
    forceUpdate: forceUpdate,
    options: options,
    onProgress: onProgress,
    source: () async {
      final ByteData data;
      try {
        data = await (bundle ?? rootBundle).load(assetPath);
      } on Object catch (error) {
        throw JMDictException('The asset $assetPath cannot be loaded.', error);
      }
      return BytesSource(
        TransferableTypedData.fromList([
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        ]),
      );
    },
  );

  /// Initializes the dictionary from a JMdict file on the device.
  ///
  /// [xmlFile] is either the XML file itself or the compressed `JMdict.gz`;
  /// the two are told apart by their content, not by their name.
  ///
  /// The file is only imported when the local database is empty or
  /// [forceUpdate] is set, in which case it replaces the current content.
  /// [options] select the part of the file to keep, [onProgress] is told how
  /// far the import is, and [directory] is where the database is stored, see
  /// [open].
  ///
  /// When an import is already running, the returned future completes
  /// together with it and nothing else happens.
  ///
  /// Throws a [JMDictException] when the file does not exist or is not a
  /// JMdict file. A failed import leaves the previous content in place.
  Future<void> initFromFile({
    required File xmlFile,
    bool forceUpdate = false,
    JMDictImportOptions options = const JMDictImportOptions(),
    JMDictProgressCallback? onProgress,
    Directory? directory,
  }) => _init(
    directory: directory,
    forceUpdate: forceUpdate,
    options: options,
    onProgress: onProgress,
    source: () async => FileSource(xmlFile.absolute.path),
  );

  /// Initializes the dictionary by downloading a JMdict file.
  ///
  /// The file is downloaded from [archiveUri], which defaults to
  /// [defaultArchiveUri], and imported while it arrives; nothing is stored
  /// besides the database. The address has to serve `JMdict.gz` or the plain
  /// XML file. The default file is about 22 MB.
  ///
  /// [timeout] limits how long to wait for the connection, for the response
  /// and for each further piece of data. There is no limit by default, and
  /// none on the duration of the whole download.
  ///
  /// The file is only downloaded when the local database is empty or
  /// [forceUpdate] is set, in which case it replaces the current content.
  /// [options] select the part of the file to keep, [onProgress] is told how
  /// far the import is, and [directory] is where the database is stored, see
  /// [open].
  ///
  /// When an import is already running, the returned future completes
  /// together with it and nothing else happens.
  ///
  /// Throws a [JMDictException] when the download fails or does not deliver
  /// a JMdict file. A failed import leaves the previous content in place.
  ///
  /// The app needs permission to access the network: the
  /// `android.permission.INTERNET` permission on Android and the
  /// `com.apple.security.network.client` entitlement on macOS.
  Future<void> initFromNetwork({
    Uri? archiveUri,
    bool forceUpdate = false,
    Duration? timeout,
    JMDictImportOptions options = const JMDictImportOptions(),
    JMDictProgressCallback? onProgress,
    Directory? directory,
  }) => _init(
    directory: directory,
    forceUpdate: forceUpdate,
    options: options,
    onProgress: onProgress,
    source: () async =>
        NetworkSource(archiveUri ?? defaultArchiveUri, timeout: timeout),
  );

  Future<void> _init({
    required Directory? directory,
    required bool forceUpdate,
    required JMDictImportOptions options,
    required JMDictProgressCallback? onProgress,
    required Future<ImportSource> Function() source,
  }) async {
    await open(directory: directory);
    final running = _importing;
    if (running != null) return running;
    if (isNotEmpty && !forceUpdate) return;
    await _import(source, options, onProgress);
  }

  /// Replaces the dictionary with a freshly downloaded one.
  ///
  /// The file is downloaded from [archiveUri], which defaults to
  /// [defaultArchiveUri]. See [initFromNetwork] for [timeout] and the
  /// requirements on the address.
  ///
  /// [options] select the part of the file to keep. When omitted, the
  /// selection of the current content is used again, so a database that was
  /// imported with English glossaries only stays that way.
  ///
  /// Searches keep working on the current content while the update runs and
  /// see the new content once the returned future completes.
  ///
  /// Throws a [StateError] when the dictionary is not initialized or another
  /// import is running, and a [JMDictException] when the download fails or
  /// does not deliver a JMdict file, in which case the current content stays
  /// in place.
  Future<void> update({
    Uri? archiveUri,
    Duration? timeout,
    JMDictImportOptions? options,
    JMDictProgressCallback? onProgress,
  }) {
    _requireDatabase();
    if (_importing != null) {
      throw StateError('Another import is already running.');
    }
    final current = _info;
    return _import(
      () async =>
          NetworkSource(archiveUri ?? defaultArchiveUri, timeout: timeout),
      options ??
          JMDictImportOptions(
            languages: current?.languages,
            commonOnly: current?.commonOnly ?? false,
          ),
      onProgress,
    );
  }

  Future<void> _import(
    Future<ImportSource> Function() source,
    JMDictImportOptions options,
    JMDictProgressCallback? onProgress,
  ) {
    final database = _requireDatabase();
    final file = _file!;
    return _importing = _runImport(
      database,
      file,
      source,
      options,
      onProgress,
    ).whenComplete(() => _importing = null);
  }

  Future<void> _runImport(
    JMDictDatabase database,
    File file,
    Future<ImportSource> Function() source,
    JMDictImportOptions options,
    JMDictProgressCallback? onProgress,
  ) async {
    var last = const JMDictProgress(stage: JMDictImportStage.preparing);
    onProgress?.call(last);
    final resolved = await source();

    final port = ReceivePort();
    port.listen((message) {
      final [stage, entries, bytes, total] = message as List<Object?>;
      last = JMDictProgress(
        stage: JMDictImportStage.values[stage! as int],
        entriesProcessed: entries! as int,
        bytesRead: bytes! as int,
        totalBytes: (total! as int) < 0 ? null : total as int,
      );
      onProgress?.call(last);
    });
    try {
      final request = ImportRequest(
        databasePath: file.path,
        source: resolved,
        languages: options.languages?.map((language) => language.code).toSet(),
        commonOnly: options.commonOnly,
        progressPort: onProgress == null ? null : port.sendPort,
      );
      final written = await compute(
        runImport,
        request,
        debugLabel: 'JMDict import',
      );
      port.close();
      if (identical(_database, database)) {
        _info = await _readInfo(database);
      }
      onProgress?.call(
        JMDictProgress(
          stage: JMDictImportStage.done,
          entriesProcessed: written,
          bytesRead: last.bytesRead,
          totalBytes: last.totalBytes,
        ),
      );
    } finally {
      port.close();
    }
  }

  /// Searches the dictionary for [keyword].
  ///
  /// What the keyword is compared with depends on the scripts it is written
  /// in:
  ///
  /// * `kensaku` (romaji) finds entries by their romanised reading and by
  ///   their glossaries, so English and other glossary languages are searched
  ///   the same way.
  /// * `けんさく` or `ケンサク` (kana) finds entries by their reading. Hiragana
  ///   and katakana are interchangeable.
  /// * `検索` (kanji, or kanji with okurigana) finds entries by their written
  ///   form.
  /// * `tabe物`, `たべ物` or `食べmono` (mixed) finds `食べ物`: the kanji have to
  ///   appear in the written form and the kana or romaji in the reading, in
  ///   that order.
  ///
  /// Full-width and half-width letters and upper and lower case are treated
  /// alike. Glossaries are compared case-insensitively for ASCII letters only.
  ///
  /// [matchMode] decides whether the text has to contain, begin with or
  /// equal the keyword. [filter] narrows the result down to entries with
  /// certain traits; with an empty [keyword] and a filter that is not empty,
  /// every entry passing the filter is returned. An empty keyword without a
  /// filter finds nothing.
  ///
  /// The entries are ordered by [sort], reversed when [descending] is set.
  /// [limit] caps their number and [offset] skips that many from the start,
  /// which together page through a result. Passing a [limit] is strongly
  /// recommended: a short keyword can match tens of thousands of entries.
  ///
  /// ```dart
  /// // The second page of 20 common godan verbs containing "mi".
  /// final entries = await JMDict().search(
  ///   keyword: 'mi',
  ///   filter: const JMDictFilter(
  ///     partOfSpeeches: {PartOfSpeech.v5r, PartOfSpeech.v5m},
  ///     commonOnly: true,
  ///   ),
  ///   sort: JMDictSort.frequency,
  ///   limit: 20,
  ///   offset: 20,
  /// );
  /// ```
  ///
  /// Throws a [StateError] when the dictionary is not initialized and a
  /// [RangeError] when [limit] or [offset] is negative.
  Future<List<JMDictEntry>> search({
    required String keyword,
    int? limit,
    int? offset,
    JMDictMatchMode matchMode = JMDictMatchMode.contains,
    JMDictFilter filter = JMDictFilter.none,
    JMDictSort sort = JMDictSort.relevance,
    bool descending = false,
  }) async {
    final database = _requireDatabase();
    if (limit != null) RangeError.checkNotNegative(limit, 'limit');
    if (offset != null) RangeError.checkNotNegative(offset, 'offset');

    final plan = SearchPlan(keyword, matchMode);
    if ((plan.isEmpty && filter.isEmpty) || limit == 0) return const [];

    final query = buildSearchQuery(
      plan: plan,
      filter: filter,
      sort: sort,
      descending: descending,
      limit: limit,
      offset: offset,
    );
    final rows = await database
        .customSelect(query.sql, variables: query.variables)
        .get();
    return loadEntries(database, [
      for (final row in rows) row.read<int>('id'),
    ], languages: _codes(filter.languages));
  }

  /// Returns the number of entries [search] finds for the same [keyword],
  /// [matchMode] and [filter] when no limit is given.
  ///
  /// Called without arguments it returns `0`, like a search for an empty
  /// keyword; use [entryCount] for the size of the dictionary.
  ///
  /// Throws a [StateError] when the dictionary is not initialized.
  Future<int> count({
    String keyword = '',
    JMDictMatchMode matchMode = JMDictMatchMode.contains,
    JMDictFilter filter = JMDictFilter.none,
  }) async {
    final database = _requireDatabase();
    final plan = SearchPlan(keyword, matchMode);
    if (plan.isEmpty && filter.isEmpty) return 0;

    final query = buildSearchQuery(plan: plan, filter: filter, countOnly: true);
    final row = await database
        .customSelect(query.sql, variables: query.variables)
        .getSingle();
    return row.read<int>('c');
  }

  /// Returns the entry with the given [entrySequence], or `null` when the
  /// dictionary has none.
  ///
  /// When [languages] is not empty, the entry only contains the senses
  /// written in these languages.
  ///
  /// Throws a [StateError] when the dictionary is not initialized.
  Future<JMDictEntry?> getEntry(
    int entrySequence, {
    Set<SenseLanguage> languages = const {},
  }) async {
    final entries = await loadEntries(_requireDatabase(), [
      entrySequence,
    ], languages: _codes(languages));
    return entries.firstOrNull;
  }

  /// Removes the dictionary from the local database and gives the space it
  /// took back to the device.
  ///
  /// The database stays open, and [isEmpty] is `true` afterwards.
  ///
  /// Throws a [StateError] when the dictionary is not initialized or an
  /// import is running.
  Future<void> clear() async {
    final database = _requireDatabase();
    if (_importing != null) {
      throw StateError('The dictionary cannot be cleared during an import.');
    }
    await database.transaction(() async {
      for (final table in database.contentTables.reversed) {
        await database.delete(table).go();
      }
    });
    await database.customStatement('VACUUM');
    _info = null;
  }

  /// Closes the local database.
  ///
  /// A running import is awaited first. The instance can be initialized
  /// again afterwards. Does nothing when the database is not open.
  Future<void> close() async {
    await _opening;
    try {
      await _importing;
    } on Object {
      // The caller of the import is the one to hear about its failure.
    }
    final database = _database;
    _database = null;
    _file = null;
    _info = null;
    await database?.close();
  }

  /// Deletes the `JMdict` and `JMdict.gz` files that versions before 1.0.0 of
  /// this package left in the temporary directory of the app.
  ///
  /// Since 1.0.0 a dictionary file is imported while it is read and no
  /// temporary copy is made, so this is only useful once after upgrading.
  Future<void> removeCachedFiles() async {
    final directory = await getTemporaryDirectory();
    for (final name in const ['JMdict', 'JMdict.gz']) {
      final file = File(p.join(directory.path, name));
      if (file.existsSync()) await file.delete();
    }
  }

  /// Deletes the ObjectBox store that versions before 1.0.0 of this package
  /// kept the dictionary in, and returns whether there was one.
  ///
  /// The store is the `objectbox` folder inside the application documents
  /// directory, which is the default location of every ObjectBox store.
  /// **Do not call this if the app uses ObjectBox itself** with the default
  /// location, as its data lives in the same folder.
  Future<bool> deleteLegacyStore() async {
    final documents = await getApplicationDocumentsDirectory();
    final store = Directory(p.join(documents.path, 'objectbox'));
    if (!File(p.join(store.path, 'data.mdb')).existsSync()) return false;
    await store.delete(recursive: true);
    return true;
  }

  JMDictDatabase _requireDatabase() =>
      _database ??
      (throw StateError(
        'JMDict is not initialized. Await initFromAsset(), initFromFile(), '
        'initFromNetwork() or open() first.',
      ));

  static Set<String>? _codes(Set<SenseLanguage> languages) => languages.isEmpty
      ? null
      : {for (final language in languages) language.code};

  static Future<JMDictInfo?> _readInfo(JMDictDatabase database) async {
    final facts = {
      for (final row in await database.select(database.metadata).get())
        row.key: row.value,
    };
    final entryCount = int.tryParse(facts[MetadataKeys.entryCount] ?? '');
    final importedAt = DateTime.tryParse(facts[MetadataKeys.importedAt] ?? '');
    if (entryCount == null || entryCount == 0 || importedAt == null) {
      return null;
    }
    final languages = facts[MetadataKeys.languages];
    return JMDictInfo(
      entryCount: entryCount,
      importedAt: importedAt,
      dictionaryDate: DateTime.tryParse(
        facts[MetadataKeys.dictionaryDate] ?? '',
      ),
      languages: languages == null || languages == '*'
          ? null
          : Set.unmodifiable(
              languages.split(',').map(SenseLanguage.fromCode).nonNulls,
            ),
      commonOnly: facts[MetadataKeys.commonOnly] == '1',
    );
  }
}
