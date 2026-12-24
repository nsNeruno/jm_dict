import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:xml/xml_events.dart';

import '../database/database.dart';
import '../database/tables.dart';
import '../exceptions.dart';
import '../options.dart';
import '../text.dart';
import 'parser.dart';

/// Where the import isolate reads the dictionary from.
sealed class ImportSource {
  const ImportSource();
}

/// A dictionary file that is already in memory, such as a Flutter asset.
final class BytesSource extends ImportSource {
  /// Wraps [data], which is handed over to the import isolate without a copy.
  const BytesSource(this.data);

  /// The bytes of the file.
  final TransferableTypedData data;
}

/// A dictionary file on disk.
final class FileSource extends ImportSource {
  /// Reads the file at [path].
  const FileSource(this.path);

  /// The path of the file.
  final String path;
}

/// A dictionary file that is downloaded while it is imported.
final class NetworkSource extends ImportSource {
  /// Downloads [uri].
  const NetworkSource(this.uri, {this.timeout});

  /// The address of the file.
  final Uri uri;

  /// The longest time to wait for the connection, the response and each
  /// piece of data.
  final Duration? timeout;
}

/// Everything the import isolate needs, see [runImport].
class ImportRequest {
  /// Creates a request.
  const ImportRequest({
    required this.databasePath,
    required this.source,
    this.languages,
    this.commonOnly = false,
    this.progressPort,
  });

  /// The path of the SQLite file to write to.
  final String databasePath;

  /// Where to read the dictionary from.
  final ImportSource source;

  /// The codes of the glossary languages to keep, `null` for all.
  final Set<String>? languages;

  /// Whether to keep only common entries.
  final bool commonOnly;

  /// Receives `[stage index, entries, bytes read, total bytes or -1]` lists.
  final SendPort? progressPort;
}

/// The number of entries written per batch.
const int _batchSize = 1000;

/// The size of the pieces an in-memory file is fed to the decoder in.
///
/// Small pieces keep the decoded text from piling up in memory while the
/// database is busy writing.
const int _chunkSize = 64 * 1024;

/// The priority markers that make an element common ("(P)" in EDICT).
const Set<String> _commonMarkers = {'news1', 'ichi1', 'spec1', 'spec2', 'gai1'};

/// The priority markers of the second tier.
const Set<String> _secondaryMarkers = {'news2', 'ichi2', 'gai2'};

final RegExp _nfPattern = RegExp(r'^nf(\d{2})$');

/// Whether any of the priority [markers] makes an element common.
bool isCommonPriority(Iterable<String> markers) =>
    markers.any(_commonMarkers.contains);

/// Condenses the priority [markers] of all elements of an entry into one
/// number that sorts frequently used words first.
///
/// * `1`–`48`: the best `nfxx` frequency-of-use ranking of the entry.
/// * `50`: common, but without a ranking.
/// * `70`: only listed in a second-tier reference.
/// * `99`: not listed anywhere.
int priorityScore(Iterable<String> markers) {
  var score = 99;
  for (final marker in markers) {
    final match = _nfPattern.firstMatch(marker);
    final int candidate;
    if (match != null) {
      candidate = int.parse(match[1]!);
    } else if (_commonMarkers.contains(marker)) {
      candidate = 50;
    } else if (_secondaryMarkers.contains(marker)) {
      candidate = 70;
    } else {
      continue;
    }
    if (candidate < score) score = candidate;
  }
  return score;
}

/// Decodes a stream of bytes into text, transparently decompressing it when
/// it starts with the gzip magic number.
///
/// This is what lets `JMdict.gz` and the plain `JMdict` XML file be used
/// interchangeably.
Stream<String> decodeDictionary(Stream<List<int>> bytes) =>
    Stream<String>.eventTransformed(bytes, _SniffingSink.new);

class _SniffingSink implements EventSink<List<int>> {
  _SniffingSink(this._output);

  final EventSink<String> _output;
  final BytesBuilder _head = BytesBuilder();
  ByteConversionSink? _input;

  @override
  void add(List<int> chunk) {
    var input = _input;
    if (input == null) {
      _head.add(chunk);
      if (_head.length < 2) return;
      final head = _head.takeBytes();
      input = _input = _open(gzipped: head[0] == 0x1f && head[1] == 0x8b);
      chunk = head;
    }
    input.add(chunk);
  }

  ByteConversionSink _open({required bool gzipped}) {
    final text = utf8.decoder.startChunkedConversion(_output);
    return gzipped ? gzip.decoder.startChunkedConversion(text) : text;
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _output.addError(error, stackTrace);

  @override
  void close() {
    final input = _input;
    if (input == null) {
      _output.close();
    } else {
      // Flushes the decoders, which close the output in turn.
      input.close();
    }
  }
}

/// Imports the dictionary described by [request] and returns the number of
/// entries written.
///
/// It is meant to run on its own isolate: it opens a connection of its own to
/// the database file and does all parsing and writing synchronously on it.
/// The whole import is one transaction, so a failure leaves the previous
/// content untouched, and readers on other connections keep seeing the
/// previous content until the import commits.
///
/// Throws a [JMDictException] when the source cannot be read or holds no
/// entries.
Future<int> runImport(ImportRequest request) async {
  final progress = _ProgressReporter(request.progressPort);
  progress.report(JMDictImportStage.preparing);

  final HttpClient? client = request.source is NetworkSource
      ? (HttpClient()..autoUncompress = false)
      : null;
  final database = JMDictDatabase(openDirect(File(request.databasePath)));
  try {
    final bytes = await _open(request.source, client, progress);
    final writer = _Writer(database, request);
    final parser = JMdictParser(onEntry: writer.add);
    final events = decodeDictionary(bytes)
        .toXmlEvents(entityMapping: const JMdictEntityMapping());

    await database.transaction(() async {
      for (final table in database.contentTables.reversed) {
        await database.delete(table).go();
      }
      progress.report(JMDictImportStage.importing);
      await for (final chunk in events) {
        chunk.forEach(parser.add);
        if (writer.pending >= _batchSize) {
          await writer.flush();
          progress.entries = writer.written;
          progress.report(JMDictImportStage.importing);
        }
      }
      await writer.flush();
      progress.entries = writer.written;
      if (writer.written == 0) {
        throw JMDictException(
          parser.sawRoot
              ? 'The dictionary file holds no entry that matches the import '
                    'options.'
              : 'The source is not a JMdict XML file.',
        );
      }
      progress.report(JMDictImportStage.finalizing, force: true);
      await _writeMetadata(database, request, parser, writer.written);
    });
    // Folds the write-ahead log back into the database file, so the import
    // does not leave a log of the size of the dictionary behind.
    await database.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    return writer.written;
  } on JMDictException {
    rethrow;
  } on Object catch (error) {
    // Errors of dart:io, the decoders and SQLite are not all sendable across
    // isolates, their text is.
    throw JMDictException('Importing the dictionary failed.', '$error');
  } finally {
    client?.close(force: true);
    await database.close();
  }
}

Future<Stream<List<int>>> _open(
  ImportSource source,
  HttpClient? client,
  _ProgressReporter progress,
) async {
  final Stream<List<int>> stream;
  switch (source) {
    case BytesSource(:final data):
      final bytes = data.materialize().asUint8List();
      progress.total = bytes.length;
      stream = Stream.fromIterable(_chunks(bytes));
    case FileSource(:final path):
      final file = File(path);
      if (!file.existsSync()) {
        throw JMDictException('The dictionary file $path does not exist.');
      }
      progress.total = file.lengthSync();
      stream = file.openRead();
    case NetworkSource(:final uri, :final timeout):
      client!.connectionTimeout = timeout;
      final request = await client.getUrl(uri);
      final pending = request.close();
      final response = await (timeout == null
          ? pending
          : pending.timeout(timeout));
      if (response.statusCode != HttpStatus.ok) {
        throw JMDictException(
          'Downloading $uri failed with HTTP status ${response.statusCode}.',
        );
      }
      if (response.contentLength > 0) progress.total = response.contentLength;
      stream = timeout == null ? response : response.timeout(timeout);
  }
  return stream.map((chunk) {
    progress.bytes += chunk.length;
    return chunk;
  });
}

Iterable<Uint8List> _chunks(Uint8List bytes) sync* {
  for (var start = 0; start < bytes.length; start += _chunkSize) {
    final end = start + _chunkSize;
    yield Uint8List.sublistView(
      bytes,
      start,
      end < bytes.length ? end : bytes.length,
    );
  }
}

Future<void> _writeMetadata(
  JMDictDatabase database,
  ImportRequest request,
  JMdictParser parser,
  int entryCount,
) {
  final languages = request.languages;
  final facts = {
    MetadataKeys.entryCount: '$entryCount',
    MetadataKeys.importedAt: DateTime.now().toUtc().toIso8601String(),
    MetadataKeys.languages: languages == null
        ? '*'
        : (languages.toList()..sort()).join(','),
    MetadataKeys.commonOnly: request.commonOnly ? '1' : '0',
    MetadataKeys.dictionaryDate: ?parser.dictionaryDate,
  };
  return database.batch((batch) {
    batch.insertAll(database.metadata, [
      for (final MapEntry(:key, :value) in facts.entries)
        MetadataRow(key: key, value: value),
    ]);
  });
}

/// Sends progress to the isolate that started the import, at most ten times
/// per second.
class _ProgressReporter {
  _ProgressReporter(this._port);

  final SendPort? _port;
  final Stopwatch _sinceLast = Stopwatch()..start();
  JMDictImportStage? _lastStage;

  int entries = 0;
  int bytes = 0;
  int total = -1;

  void report(JMDictImportStage stage, {bool force = false}) {
    final port = _port;
    if (port == null) return;
    final due = _sinceLast.elapsedMilliseconds >= 100;
    if (!force && stage == _lastStage && !due) return;
    _lastStage = stage;
    _sinceLast.reset();
    port.send([stage.index, entries, bytes, total]);
  }
}

/// Converts parsed entries into rows and writes them in batches.
class _Writer {
  _Writer(this._database, ImportRequest request)
    : _languages = request.languages,
      _commonOnly = request.commonOnly;

  final JMDictDatabase _database;
  final Set<String>? _languages;
  final bool _commonOnly;

  final List<EntryRow> _entries = [];
  final List<KanjiRow> _kanji = [];
  final List<ReadingRow> _readings = [];
  final List<SenseRow> _senses = [];
  final List<GlossRow> _glosses = [];

  /// The number of entries written to the database.
  int written = 0;

  /// The number of entries waiting to be written.
  int get pending => _entries.length;

  /// Queues [entry], unless the import options or the entry itself rule it
  /// out.
  void add(ParsedEntry entry) {
    final id = entry.sequence;
    if (id == null || entry.readings.isEmpty) return;

    final markers = [
      for (final kanji in entry.kanji) ...kanji.priorities,
      for (final reading in entry.readings) ...reading.priorities,
    ];
    final common = isCommonPriority(markers);
    if (_commonOnly && !common) return;

    final senses = _selectSenses(entry.senses);
    if (senses.isEmpty) return;

    _entries.add(
      EntryRow(id: id, common: common, priority: priorityScore(markers)),
    );
    for (final (position, kanji) in entry.kanji.indexed) {
      _kanji.add(
        KanjiRow(
          entryId: id,
          position: position,
          element: kanji.element,
          normalized: foldText(kanji.element),
          information: _orNull(kanji.information),
          priorities: _orNull(kanji.priorities),
        ),
      );
    }
    for (final (position, reading) in entry.readings.indexed) {
      _readings.add(
        ReadingRow(
          entryId: id,
          position: position,
          element: reading.element,
          normalized: foldText(reading.element),
          romaji: toRomaji(reading.element),
          noKanji: reading.noKanji,
          restrictions: _orNull(reading.restrictions),
          information: _orNull(reading.information),
          priorities: _orNull(reading.priorities),
        ),
      );
    }
    for (final (position, sense) in senses.indexed) {
      _senses.add(
        SenseRow(
          entryId: id,
          position: position,
          kanjiRestrictions: _orNull(sense.kanjiRestrictions),
          readingRestrictions: _orNull(sense.readingRestrictions),
          crossReferences: _orNull(sense.crossReferences),
          antonyms: _orNull(sense.antonyms),
          partsOfSpeech: _orNull(sense.partsOfSpeech),
          fields: _orNull(sense.fields),
          miscellaneous: _orNull(sense.miscellaneous),
          information: _orNull(sense.information),
          dialects: _orNull(sense.dialects),
          languageSources: sense.languageSources.isEmpty
              ? null
              : [
                  for (final source in sense.languageSources)
                    StoredLanguageSource(
                      language: source.language,
                      text: source.text,
                      partial: source.partial,
                      wasei: source.wasei,
                    ),
                ],
        ),
      );
      var glossPosition = 0;
      for (final gloss in sense.glosses) {
        if (!_keeps(gloss.language)) continue;
        _glosses.add(
          GlossRow(
            entryId: id,
            sensePosition: position,
            position: glossPosition++,
            language: gloss.language,
            type: gloss.type,
            content: gloss.text,
          ),
        );
      }
    }
  }

  bool _keeps(String language) => _languages?.contains(language) ?? true;

  /// Returns the senses that have a glossary in a wanted language.
  ///
  /// Senses without any glossary, which only hold a cross-reference, are
  /// English as far as JMdict is concerned.
  List<ParsedSense> _selectSenses(List<ParsedSense> senses) {
    if (_languages == null) return senses;
    return [
      for (final sense in senses)
        if (sense.glosses.isEmpty
            ? _keeps('eng')
            : sense.glosses.any((gloss) => _keeps(gloss.language)))
          sense,
    ];
  }

  static List<String>? _orNull(List<String> values) =>
      values.isEmpty ? null : values;

  /// Writes the queued rows.
  Future<void> flush() async {
    if (_entries.isEmpty) return;
    await _database.batch((batch) {
      batch
        ..insertAll(_database.entries, _entries)
        ..insertAll(_database.kanjiElements, _kanji)
        ..insertAll(_database.readingElements, _readings)
        ..insertAll(_database.senses, _senses)
        ..insertAll(_database.glosses, _glosses);
    });
    written += _entries.length;
    _entries.clear();
    _kanji.clear();
    _readings.clear();
    _senses.clear();
    _glosses.clear();
  }
}
