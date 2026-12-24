import 'package:drift/drift.dart';

import '../database/database.dart';
import '../enums.dart';
import '../models.dart';

/// The largest number of ids put into one `IN (…)` list.
const int _chunkSize = 500;

/// Loads the entries with the given [ids], in the order of [ids].
///
/// Ids without a row are left out. When [languages] is given, only the
/// glossaries written in these languages are loaded, together with the senses
/// they belong to.
Future<List<JMDictEntry>> loadEntries(
  JMDictDatabase database,
  List<int> ids, {
  Set<String>? languages,
}) async {
  final kanji = <int, List<KanjiRow>>{};
  final readings = <int, List<ReadingRow>>{};
  final senses = <int, List<SenseRow>>{};
  final glosses = <int, Map<int, List<GlossRow>>>{};

  for (var start = 0; start < ids.length; start += _chunkSize) {
    final end = start + _chunkSize;
    final chunk = ids.sublist(start, end < ids.length ? end : ids.length);

    final kanjiQuery = database.select(database.kanjiElements)
      ..where((row) => row.entryId.isIn(chunk))
      ..orderBy([
        (row) => OrderingTerm(expression: row.entryId),
        (row) => OrderingTerm(expression: row.position),
      ]);
    for (final row in await kanjiQuery.get()) {
      (kanji[row.entryId] ??= []).add(row);
    }

    final readingQuery = database.select(database.readingElements)
      ..where((row) => row.entryId.isIn(chunk))
      ..orderBy([
        (row) => OrderingTerm(expression: row.entryId),
        (row) => OrderingTerm(expression: row.position),
      ]);
    for (final row in await readingQuery.get()) {
      (readings[row.entryId] ??= []).add(row);
    }

    final senseQuery = database.select(database.senses)
      ..where((row) => row.entryId.isIn(chunk))
      ..orderBy([
        (row) => OrderingTerm(expression: row.entryId),
        (row) => OrderingTerm(expression: row.position),
      ]);
    for (final row in await senseQuery.get()) {
      (senses[row.entryId] ??= []).add(row);
    }

    final glossQuery = database.select(database.glosses)
      ..where(
        (row) => languages == null
            ? row.entryId.isIn(chunk)
            : row.entryId.isIn(chunk) & row.language.isIn(languages),
      )
      ..orderBy([
        (row) => OrderingTerm(expression: row.entryId),
        (row) => OrderingTerm(expression: row.sensePosition),
        (row) => OrderingTerm(expression: row.position),
      ]);
    for (final row in await glossQuery.get()) {
      ((glosses[row.entryId] ??= {})[row.sensePosition] ??= []).add(row);
    }
  }

  return [
    for (final id in ids)
      if (readings[id] case final entryReadings?)
        JMDictEntry(
          entrySequence: id,
          kanjiElements: _setOrNull(kanji[id]?.map(_kanji)),
          readingElements: Set.unmodifiable(entryReadings.map(_reading)),
          senseElements: Set.unmodifiable([
            for (final sense in senses[id] ?? const <SenseRow>[])
              // A sense is dropped when a language filter leaves it without
              // any glossary.
              if (languages == null || glosses[id]?[sense.position] != null)
                _sense(sense, glosses[id]?[sense.position] ?? const []),
          ]),
        ),
  ];
}

Set<T>? _setOrNull<T>(Iterable<T>? values) {
  if (values == null) return null;
  final set = Set<T>.unmodifiable(values);
  return set.isEmpty ? null : set;
}

Set<T>? _tags<T extends Object>(
  List<String>? codes,
  T? Function(String code) fromCode,
) => _setOrNull(codes?.map(fromCode).nonNulls);

/// Matches the `nfxx` priority codes, which carry a frequency ranking.
final RegExp _rankingPattern = RegExp(r'^nf(\d{2})$');

final Map<String, ReadingPriority> _prioritiesByCode = ReadingPriority.values
    .asNameMap();

/// The marker a `ke_pri`/`re_pri` [code] stands for. Every `nfxx` code is
/// [ReadingPriority.nf].
ReadingPriority? _priority(String code) => _rankingPattern.hasMatch(code)
    ? ReadingPriority.nf
    : _prioritiesByCode[code];

/// The ranking of the first `nfxx` code among [priorities].
int? _ranking(List<String>? priorities) => priorities
    ?.map(_rankingPattern.firstMatch)
    .nonNulls
    .map((match) => int.parse(match[1]!))
    .firstOrNull;

KanjiElement _kanji(KanjiRow row) => KanjiElement(
  element: row.element,
  information: _tags(row.information, KanjiInfo.fromCode),
  priorities: _tags(row.priorities, _priority),
  frequencyOfUseRanking: _ranking(row.priorities),
);

ReadingElement _reading(ReadingRow row) => ReadingElement(
  element: row.element,
  romaji: row.romaji,
  readingRestrictions: _setOrNull(row.restrictions),
  information: _tags(row.information, ReadingInfo.fromCode),
  priorities: _tags(row.priorities, _priority),
  frequencyOfUseRanking: _ranking(row.priorities),
  noKanji: row.noKanji,
);

SenseElement _sense(SenseRow row, List<GlossRow> glosses) => SenseElement(
  kanjiRestrictions: _setOrNull(row.kanjiRestrictions),
  readingRestrictions: _setOrNull(row.readingRestrictions),
  crossReferences: _setOrNull(row.crossReferences),
  antonyms: _setOrNull(row.antonyms),
  partOfSpeeches: _tags(row.partsOfSpeech, PartOfSpeech.fromCode),
  fields: _tags(row.fields, SenseField.fromCode),
  miscellaneous: _tags(row.miscellaneous, SenseMiscellaneous.fromCode),
  information: _setOrNull(row.information),
  dialects: _tags(row.dialects, Dialect.fromCode),
  languageSources: _setOrNull(
    row.languageSources?.map(
      (source) => SenseLanguageSource(
        source: source.text,
        languageCode: source.language,
        type: source.partial
            ? SourceLanguageType.part
            : SourceLanguageType.full,
        isWasei: source.wasei,
      ),
    ),
  ),
  glossaries: Set.unmodifiable(
    glosses.map(
      (gloss) => SenseGlossary(
        text: gloss.content,
        languageCode: gloss.language,
        type: gloss.type == null ? null : GlossaryType.fromCode(gloss.type!),
      ),
    ),
  ),
);
