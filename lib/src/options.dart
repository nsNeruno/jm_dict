/// @docImport '../jm_dict.dart';
///
/// The option, progress and information types of the public API.
library;

import 'enums.dart';

/// How a keyword has to relate to the text of an entry for it to match.
///
/// The text is, depending on the keyword, a written form, a reading, its
/// romaji or a glossary. See [JMDict.search].
enum JMDictMatchMode {
  /// The text contains the keyword anywhere.
  contains,

  /// The text begins with the keyword.
  startsWith,

  /// The text is the keyword.
  exact,
}

/// The order of the entries returned by [JMDict.search].
enum JMDictSort {
  /// Best match first.
  ///
  /// An exact match comes before a text that merely begins with the keyword,
  /// which comes before a glossary that contains the keyword as a whole word,
  /// which comes before any other match. Equally good matches are ordered
  /// like [frequency].
  relevance,

  /// Most frequently used word first.
  ///
  /// Entries with a frequency-of-use ranking come first, in the order of the
  /// ranking, followed by the other common entries and then by the rest.
  /// Equally frequent entries are ordered like [relevance].
  frequency,

  /// Gojūon order of the first reading of the entry, with katakana sorted
  /// like hiragana.
  reading,

  /// Ascending [JMDictEntry.entrySequence], the order of the JMdict file.
  entrySequence,
}

/// Narrows a search down to entries with certain traits.
///
/// Every criterion that is given has to be met. Within one criterion, any of
/// its values is enough. [partOfSpeeches], [fields], [miscellaneous] and
/// [dialects] have to be met by the same sense: asking for
/// [PartOfSpeech.v5r] and [Dialect.ksb] finds entries with a sense that is
/// both a godan verb and Kansai dialect.
///
/// ```dart
/// const JMDictFilter(
///   partOfSpeeches: {PartOfSpeech.adj_i, PartOfSpeech.adj_na},
///   commonOnly: true,
/// );
/// ```
class JMDictFilter {
  /// Creates a filter. Criteria left empty do not restrict the search.
  const JMDictFilter({
    this.partOfSpeeches = const {},
    this.fields = const {},
    this.miscellaneous = const {},
    this.dialects = const {},
    this.languages = const {},
    this.commonOnly = false,
  });

  /// A filter that accepts every entry.
  static const JMDictFilter none = JMDictFilter();

  /// Keeps entries with a sense of one of these parts of speech.
  final Set<PartOfSpeech> partOfSpeeches;

  /// Keeps entries with a sense in one of these fields of application.
  final Set<SenseField> fields;

  /// Keeps entries with a sense carrying one of these markers.
  final Set<SenseMiscellaneous> miscellaneous;

  /// Keeps entries with a sense associated with one of these dialects.
  final Set<Dialect> dialects;

  /// The glossary languages to work with.
  ///
  /// When it is not empty, keywords are only looked up in glossaries of
  /// these languages, entries without a glossary in one of them are left out,
  /// and the returned entries only contain the senses written in them.
  ///
  /// JMdict states parts of speech, fields, markers and dialects on the
  /// English senses only, so the senses of other languages come without them.
  final Set<SenseLanguage> languages;

  /// Keeps only entries that are common, see [JMDictEntry.isCommon].
  final bool commonOnly;

  /// Whether no criterion is set.
  bool get isEmpty =>
      partOfSpeeches.isEmpty &&
      fields.isEmpty &&
      miscellaneous.isEmpty &&
      dialects.isEmpty &&
      languages.isEmpty &&
      !commonOnly;

  /// Whether at least one criterion is set.
  bool get isNotEmpty => !isEmpty;

  /// Returns a copy of this filter with the given criteria replaced.
  JMDictFilter copyWith({
    Set<PartOfSpeech>? partOfSpeeches,
    Set<SenseField>? fields,
    Set<SenseMiscellaneous>? miscellaneous,
    Set<Dialect>? dialects,
    Set<SenseLanguage>? languages,
    bool? commonOnly,
  }) => JMDictFilter(
    partOfSpeeches: partOfSpeeches ?? this.partOfSpeeches,
    fields: fields ?? this.fields,
    miscellaneous: miscellaneous ?? this.miscellaneous,
    dialects: dialects ?? this.dialects,
    languages: languages ?? this.languages,
    commonOnly: commonOnly ?? this.commonOnly,
  );
}

/// Chooses which part of a JMdict file is written to the local database.
///
/// The multilingual `JMdict.gz` holds glossaries in nine languages. Keeping
/// only the ones an app shows shrinks the database and speeds up searches in
/// glossaries: with English alone the database is half the size of the whole
/// file, and with [commonOnly] on top it is less than a tenth.
///
/// ```dart
/// const JMDictImportOptions(languages: {SenseLanguage.eng});
/// ```
class JMDictImportOptions {
  /// Creates import options. The defaults import the whole file.
  const JMDictImportOptions({this.languages, this.commonOnly = false});

  /// The glossary languages to keep, or `null` to keep all of them.
  ///
  /// Senses written in another language are skipped, and so are entries that
  /// are left without any sense.
  ///
  /// JMdict states parts of speech, fields, markers and dialects on the
  /// English senses only. Leave [SenseLanguage.eng] in the set if the app
  /// shows them or filters by them.
  final Set<SenseLanguage>? languages;

  /// Whether to keep only common entries, see [JMDictEntry.isCommon].
  ///
  /// That is about one entry in nine.
  final bool commonOnly;
}

/// The phase an import is in, see [JMDictProgress.stage].
enum JMDictImportStage {
  /// The source is being opened: the asset is read, the file is opened or
  /// the download is being started.
  preparing,

  /// Entries are being read from the source and written to the database.
  importing,

  /// All entries are written and the database is being finalized.
  finalizing,

  /// The import is complete and the new content can be searched.
  done,
}

/// A snapshot of a running import, passed to a [JMDictProgressCallback].
class JMDictProgress {
  /// Creates a progress snapshot.
  const JMDictProgress({
    required this.stage,
    this.entriesProcessed = 0,
    this.bytesRead = 0,
    this.totalBytes,
  });

  /// The phase the import is in.
  final JMDictImportStage stage;

  /// The number of entries written to the database so far.
  final int entriesProcessed;

  /// The number of bytes consumed from the source so far.
  ///
  /// For a compressed source these are compressed bytes. When downloading,
  /// they are the bytes received.
  final int bytesRead;

  /// The size of the source in bytes, or `null` when a download does not
  /// announce its size.
  final int? totalBytes;

  /// The completed share of the import between `0.0` and `1.0`, or `null`
  /// when [totalBytes] is unknown.
  double? get fraction {
    if (stage == JMDictImportStage.done) return 1;
    final total = totalBytes;
    if (total == null || total <= 0) return null;
    return (bytesRead / total).clamp(0.0, 1.0);
  }

  @override
  String toString() =>
      'JMDictProgress(${stage.name}, $entriesProcessed entries, '
      '$bytesRead/${totalBytes ?? '?'} bytes)';
}

/// Receives the progress of an import.
///
/// It is called on the isolate that started the import, a few times per
/// second at most.
typedef JMDictProgressCallback = void Function(JMDictProgress progress);

/// Facts about the dictionary held by the local database, see [JMDict.info].
class JMDictInfo {
  /// Creates a dictionary description.
  const JMDictInfo({
    required this.entryCount,
    required this.importedAt,
    this.dictionaryDate,
    this.languages,
    this.commonOnly = false,
  });

  /// The number of entries in the database.
  final int entryCount;

  /// The day the JMdict file was generated, taken from its
  /// `JMdict created` comment, or `null` when the file has none.
  final DateTime? dictionaryDate;

  /// When the import into the local database finished.
  final DateTime importedAt;

  /// The glossary languages kept by the import, or `null` when all languages
  /// of the file were kept. See [JMDictImportOptions.languages].
  final Set<SenseLanguage>? languages;

  /// Whether the import kept only common entries. See
  /// [JMDictImportOptions.commonOnly].
  final bool commonOnly;

  @override
  String toString() =>
      'JMDictInfo($entryCount entries, dictionary of '
      '${dictionaryDate?.toIso8601String().substring(0, 10) ?? 'unknown date'})';
}
