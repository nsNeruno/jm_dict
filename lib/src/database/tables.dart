import 'dart:convert';

import 'package:drift/drift.dart';

/// Stores a list of strings as a JSON array.
///
/// The coded values of JMdict (`"n"`, `"v5k"`, …) are stored this way, which
/// lets a filter look for `"v5k"` including the quotes without matching
/// `v5k-s`.
class StringListConverter extends TypeConverter<List<String>, String> {
  /// Creates the converter.
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// The source word of a loanword as stored inside [Senses.languageSources].
class StoredLanguageSource {
  /// Creates a stored loanword source.
  const StoredLanguageSource({
    required this.language,
    this.text,
    this.partial = false,
    this.wasei = false,
  });

  /// Reads a value written by [toJson].
  factory StoredLanguageSource.fromJson(Map<String, dynamic> json) =>
      StoredLanguageSource(
        language: json['l'] as String,
        text: json['t'] as String?,
        partial: json['p'] == true,
        wasei: json['w'] == true,
      );

  /// ISO 639-2/B code of the source language.
  final String language;

  /// The source word or phrase, if the file gives one.
  final String? text;

  /// Whether `ls_type` is `part`.
  final bool partial;

  /// Whether `ls_wasei` is set.
  final bool wasei;

  /// Returns the compact JSON object stored in the database.
  Map<String, dynamic> toJson() => {
    'l': language,
    't': ?text,
    if (partial) 'p': true,
    if (wasei) 'w': true,
  };
}

/// Stores the loanword sources of a sense as a JSON array.
class LanguageSourceListConverter
    extends TypeConverter<List<StoredLanguageSource>, String> {
  /// Creates the converter.
  const LanguageSourceListConverter();

  @override
  List<StoredLanguageSource> fromSql(String fromDb) => [
    for (final item in jsonDecode(fromDb) as List<dynamic>)
      StoredLanguageSource.fromJson(item as Map<String, dynamic>),
  ];

  @override
  String toSql(List<StoredLanguageSource> value) =>
      jsonEncode([for (final item in value) item.toJson()]);
}

/// One row per `<entry>`.
@DataClassName('EntryRow')
class Entries extends Table {
  /// The entry sequence number (`<ent_seq>`).
  IntColumn get id => integer()();

  /// Whether any kanji or reading element carries a "(P)" priority.
  BoolColumn get common => boolean()();

  /// Frequency score, smaller is more frequent. See `priorityScore`.
  IntColumn get priority => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One row per `<k_ele>`.
@DataClassName('KanjiRow')
class KanjiElements extends Table {
  /// The entry this element belongs to.
  IntColumn get entryId => integer()();

  /// Zero-based position inside the entry.
  IntColumn get position => integer()();

  /// The written form (`<keb>`).
  TextColumn get element => text()();

  /// [element] folded with `foldText`, which is what keywords are compared
  /// with.
  TextColumn get normalized => text()();

  /// The `<ke_inf>` codes.
  TextColumn get information =>
      text().map(const StringListConverter()).nullable()();

  /// The `<ke_pri>` codes.
  TextColumn get priorities =>
      text().map(const StringListConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {entryId, position};

  @override
  bool get withoutRowId => true;
}

/// One row per `<r_ele>`.
@DataClassName('ReadingRow')
class ReadingElements extends Table {
  /// The entry this element belongs to.
  IntColumn get entryId => integer()();

  /// Zero-based position inside the entry.
  IntColumn get position => integer()();

  /// The reading (`<reb>`).
  TextColumn get element => text()();

  /// [element] folded with `foldText`.
  TextColumn get normalized => text()();

  /// The romanisation of [element], see `toRomaji`.
  TextColumn get romaji => text()();

  /// Whether `<re_nokanji>` is present.
  BoolColumn get noKanji => boolean().withDefault(const Constant(false))();

  /// The `<re_restr>` values.
  TextColumn get restrictions =>
      text().map(const StringListConverter()).nullable()();

  /// The `<re_inf>` codes.
  TextColumn get information =>
      text().map(const StringListConverter()).nullable()();

  /// The `<re_pri>` codes.
  TextColumn get priorities =>
      text().map(const StringListConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {entryId, position};

  @override
  bool get withoutRowId => true;
}

/// One row per `<sense>`.
@DataClassName('SenseRow')
class Senses extends Table {
  /// The entry this sense belongs to.
  IntColumn get entryId => integer()();

  /// Zero-based position inside the entry.
  IntColumn get position => integer()();

  /// The `<stagk>` values.
  TextColumn get kanjiRestrictions =>
      text().map(const StringListConverter()).nullable()();

  /// The `<stagr>` values.
  TextColumn get readingRestrictions =>
      text().map(const StringListConverter()).nullable()();

  /// The `<xref>` values.
  TextColumn get crossReferences =>
      text().map(const StringListConverter()).nullable()();

  /// The `<ant>` values.
  TextColumn get antonyms =>
      text().map(const StringListConverter()).nullable()();

  /// The `<pos>` codes.
  TextColumn get partsOfSpeech =>
      text().map(const StringListConverter()).nullable()();

  /// The `<field>` codes.
  TextColumn get fields => text().map(const StringListConverter()).nullable()();

  /// The `<misc>` codes.
  TextColumn get miscellaneous =>
      text().map(const StringListConverter()).nullable()();

  /// The `<s_inf>` values.
  TextColumn get information =>
      text().map(const StringListConverter()).nullable()();

  /// The `<dial>` codes.
  TextColumn get dialects =>
      text().map(const StringListConverter()).nullable()();

  /// The `<lsource>` elements.
  TextColumn get languageSources =>
      text().map(const LanguageSourceListConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {entryId, position};

  @override
  bool get withoutRowId => true;
}

/// One row per `<gloss>`.
@DataClassName('GlossRow')
class Glosses extends Table {
  /// The entry this glossary belongs to.
  IntColumn get entryId => integer()();

  /// Position of the sense inside the entry, see [Senses.position].
  IntColumn get sensePosition => integer()();

  /// Zero-based position inside the sense.
  IntColumn get position => integer()();

  /// ISO 639-2/B code of the language of [content].
  TextColumn get language => text()();

  /// The `g_type` attribute.
  TextColumn get type => text().nullable()();

  /// The glossary text.
  TextColumn get content => text()();

  @override
  Set<Column<Object>> get primaryKey => {entryId, sensePosition, position};

  @override
  bool get withoutRowId => true;
}

/// Key/value facts about the imported dictionary, see `MetadataKeys`.
@DataClassName('MetadataRow')
class Metadata extends Table {
  /// The name of the fact.
  TextColumn get key => text()();

  /// Its value.
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};

  @override
  bool get withoutRowId => true;
}
