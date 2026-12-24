import 'package:drift/drift.dart';

import '../enums.dart';
import '../options.dart';
import '../text.dart';

/// A SQL statement together with the values of its numbered parameters.
class SearchQuery {
  /// Creates a query.
  const SearchQuery(this.sql, this.variables);

  /// The statement, with `?1`, `?2`, … placeholders.
  final String sql;

  /// The values of the placeholders, in the order of their number.
  final List<Variable<Object>> variables;
}

/// The different texts of an entry a keyword is compared with.
///
/// Which of them apply depends on the scripts the keyword is written in, see
/// [SearchPlan].
enum MatchSource {
  /// The written forms (`kanji_elements.normalized`).
  kanji,

  /// The readings in kana (`reading_elements.normalized`).
  reading,

  /// The romanised readings (`reading_elements.romaji`).
  romaji,

  /// The glossaries (`glosses.content`).
  gloss,

  /// A written form together with a reading, for keywords that spell one
  /// part of a word in kanji and another part in kana or romaji.
  mixed,
}

/// The outcome of analysing a keyword: what to look for, and where.
///
/// * A written form is looked up for every keyword, because written forms may
///   contain kana and Latin letters besides kanji.
/// * A keyword without kanji that contains kana is looked up in the readings.
/// * A keyword made of ASCII letters is looked up in the romanised readings.
/// * A keyword without any Japanese character is looked up in the
///   glossaries.
/// * A keyword that mixes kana or romaji with other characters is also
///   matched piecewise, see [mixedKanjiPattern].
class SearchPlan {
  /// Analyses [keyword] for a search in [mode].
  factory SearchPlan(String keyword, JMDictMatchMode mode) {
    final trimmed = keyword.trim();
    final folded = foldText(trimmed);
    if (folded.isEmpty) {
      return SearchPlan._(mode: mode, gloss: '', folded: '', japanese: '');
    }
    if (!containsJapanese(folded)) {
      return SearchPlan._(
        mode: mode,
        gloss: foldWidth(trimmed),
        folded: folded,
        japanese: folded,
        romaji: isRomajiCandidate(folded) ? foldRomaji(folded) : null,
        sources: {
          MatchSource.kanji,
          if (isRomajiCandidate(folded)) MatchSource.romaji,
          MatchSource.gloss,
        },
      );
    }
    final segments = segmentJapanese(folded);
    final japanese = segments.map((segment) => segment.text).join();
    final hasKana = segments.any((segment) => segment.script == Script.kana);
    final hasOther = segments.any((segment) => segment.script != Script.kana);
    return SearchPlan._(
      mode: mode,
      gloss: trimmed,
      folded: folded,
      japanese: japanese,
      segments: segments,
      sources: {
        MatchSource.kanji,
        if (hasKana && !japanese.runes.any(isKanji)) MatchSource.reading,
        if (hasKana && hasOther) MatchSource.mixed,
      },
    );
  }

  SearchPlan._({
    required this.mode,
    required this.gloss,
    required this.folded,
    required this.japanese,
    this.romaji,
    this.segments = const [],
    this.sources = const {},
  });

  /// How the keyword has to relate to a text.
  final JMDictMatchMode mode;

  /// The keyword as typed, without surrounding whitespace and with full-width
  /// ASCII made plain. This is what the glossaries are compared with.
  final String gloss;

  /// The keyword folded with [foldText].
  final String folded;

  /// [folded] with its romaji runs converted to hiragana. This is what the
  /// written forms and readings are compared with.
  final String japanese;

  /// The keyword prepared for a comparison with romanised readings, when it
  /// can be romaji.
  final String? romaji;

  /// The runs of kana and of other characters [japanese] consists of.
  final List<Segment> segments;

  /// The texts the keyword is compared with.
  final Set<MatchSource> sources;

  /// Whether there is nothing to look for.
  bool get isEmpty => sources.isEmpty;

  /// The `LIKE` pattern a written form has to match in a [MatchSource.mixed]
  /// lookup.
  ///
  /// The kana of the keyword may stand for kanji in the written form, so
  /// every kana run becomes "one or more characters". `たべ物` yields
  /// `_%物`, which matches `食べ物`.
  String get mixedKanjiPattern => _mixedPattern(literal: Script.other);

  /// The `LIKE` pattern a reading has to match in a [MatchSource.mixed]
  /// lookup.
  ///
  /// The kanji of the keyword stand for kana in the reading, so every run
  /// that is not kana becomes "one or more characters". `たべ物` yields
  /// `たべ_%`, which matches `たべもの`.
  String get mixedReadingPattern => _mixedPattern(literal: Script.kana);

  String _mixedPattern({required Script literal}) => [
    for (final segment in segments)
      // Runs of [Script.latin] no longer exist at this point: they became
      // kana or, when they were not romaji, other.
      (segment.script == Script.kana) == (literal == Script.kana)
          ? escapeLike(segment.text)
          : '_%',
  ].join();
}

/// Builds the SQL of a search.
///
/// The statement returns one column, `id`, holding the sequence numbers of
/// the matching entries in the requested order, or a single `COUNT(*)` when
/// [countOnly] is set.
///
/// Every match gets a score, `rank * 1000000 + sense * 1000 + length`, and an
/// entry keeps the lowest score of its matches. The rank is `0` for an exact
/// match, `1` for a text beginning with the keyword, `2` for a glossary
/// containing the keyword as a word of its own and `3` otherwise. `sense` is
/// the position of the sense a matching glossary belongs to (`0` for written
/// forms and readings) and `length` the length of the matching text, so that
/// primary meanings and short texts come first.
SearchQuery buildSearchQuery({
  required SearchPlan plan,
  required JMDictFilter filter,
  JMDictSort sort = JMDictSort.relevance,
  bool descending = false,
  int? limit,
  int? offset,
  bool countOnly = false,
}) {
  final builder = _Builder(plan, filter);
  final sources = builder.sources();
  final conditions = builder.filterConditions();
  final where = conditions.isEmpty ? '' : ' WHERE ${conditions.join(' AND ')}';
  final hasMatches = sources.isNotEmpty;

  final sql = StringBuffer();
  if (countOnly) {
    sql.write('SELECT COUNT(*) AS c FROM entries e');
    if (hasMatches) {
      sql.write(
        ' JOIN (SELECT DISTINCT entry_id FROM (${sources.join(' UNION ALL ')}))'
        ' m ON m.entry_id = e.id',
      );
    }
    sql.write(where);
    return SearchQuery(sql.toString(), builder.variables);
  }

  sql.write('SELECT e.id AS id FROM entries e');
  if (hasMatches) {
    sql.write(
      ' JOIN (SELECT entry_id, MIN(score) AS score'
      ' FROM (${sources.join(' UNION ALL ')}) GROUP BY entry_id)'
      ' m ON m.entry_id = e.id',
    );
  }
  sql.write(where);

  const firstReading =
      '(SELECT r.normalized FROM reading_elements r'
      ' WHERE r.entry_id = e.id AND r.position = 0)';
  final terms = switch (sort) {
    JMDictSort.relevance when hasMatches => [
      'm.score / 1000000',
      '(m.score % 1000000) / 1000',
      'e.priority',
      'm.score % 1000',
      'e.id',
    ],
    JMDictSort.frequency when hasMatches => ['e.priority', 'm.score', 'e.id'],
    JMDictSort.relevance || JMDictSort.frequency => ['e.priority', 'e.id'],
    JMDictSort.reading => [firstReading, 'e.id'],
    JMDictSort.entrySequence => ['e.id'],
  };
  final direction = descending ? ' DESC' : '';
  sql.write(' ORDER BY ${terms.map((term) => '$term$direction').join(', ')}');

  if (limit != null || (offset != null && offset > 0)) {
    sql.write(' LIMIT ${builder.bind(limit ?? -1)}');
    if (offset != null && offset > 0) {
      sql.write(' OFFSET ${builder.bind(offset)}');
    }
  }
  return SearchQuery(sql.toString(), builder.variables);
}

class _Builder {
  _Builder(this.plan, this.filter);

  final SearchPlan plan;
  final JMDictFilter filter;
  final List<Variable<Object>> variables = [];

  static const String _escape = r"ESCAPE '\'";

  /// Registers [value] and returns its numbered placeholder.
  String bind(Object value) {
    variables.add(switch (value) {
      final int number => Variable<int>(number),
      final String text => Variable<String>(text),
      _ => throw ArgumentError.value(value, 'value', 'Unsupported type'),
    });
    return '?${variables.length}';
  }

  JMDictMatchMode get _mode => plan.mode;

  /// Wraps an already escaped [pattern] in the wildcards of the match mode.
  String _wrap(String pattern) => switch (_mode) {
    JMDictMatchMode.contains => '%$pattern%',
    JMDictMatchMode.startsWith => '$pattern%',
    JMDictMatchMode.exact => pattern,
  };

  /// The condition and rank of comparing [column] with a plain [keyword].
  ({String condition, String rank}) _plain(String column, String keyword) {
    final exact = bind(keyword);
    if (_mode == JMDictMatchMode.exact) {
      return (condition: '$column = $exact', rank: '0');
    }
    final escaped = escapeLike(keyword);
    final pattern = bind(_wrap(escaped));
    final condition = '$column LIKE $pattern $_escape';
    if (_mode == JMDictMatchMode.startsWith) {
      return (
        condition: condition,
        rank: 'CASE WHEN $column = $exact THEN 0 ELSE 1 END',
      );
    }
    final prefix = bind('$escaped%');
    return (
      condition: condition,
      rank:
          'CASE WHEN $column = $exact THEN 0'
          ' WHEN $column LIKE $prefix $_escape THEN 1 ELSE 3 END',
    );
  }

  String _elementSource(String table, String column, String keyword) {
    final (:condition, :rank) = _plain(column, keyword);
    return 'SELECT entry_id, ($rank) * 1000000 + MIN(LENGTH($column), 999)'
        ' AS score FROM $table WHERE $condition';
  }

  String _mixedSource() {
    const column = 'k.normalized';
    final kanjiPattern = plan.mixedKanjiPattern;
    final kanji = bind(_wrap(kanjiPattern));
    final reading = bind(_wrap(plan.mixedReadingPattern));
    final String rank;
    switch (_mode) {
      case JMDictMatchMode.exact:
        rank = '0';
      case JMDictMatchMode.startsWith:
        final exact = bind(kanjiPattern);
        rank = 'CASE WHEN $column LIKE $exact $_escape THEN 0 ELSE 1 END';
      case JMDictMatchMode.contains:
        final exact = bind(kanjiPattern);
        final prefix = bind('$kanjiPattern%');
        rank =
            'CASE WHEN $column LIKE $exact $_escape THEN 0'
            ' WHEN $column LIKE $prefix $_escape THEN 1 ELSE 3 END';
    }
    return 'SELECT k.entry_id, ($rank) * 1000000'
        ' + MIN(LENGTH($column), 999) AS score FROM kanji_elements k'
        ' WHERE $column LIKE $kanji $_escape AND EXISTS ('
        'SELECT 1 FROM reading_elements r WHERE r.entry_id = k.entry_id'
        ' AND r.normalized LIKE $reading $_escape)';
  }

  String _glossSource() {
    const column = 'content';
    final keyword = plan.gloss;
    final escaped = escapeLike(keyword);
    final exact = bind(keyword);
    final String condition;
    final String rank;
    if (_mode == JMDictMatchMode.exact) {
      condition = '$column = $exact COLLATE NOCASE';
      rank = '0';
    } else {
      final pattern = bind(_wrap(escaped));
      condition = '$column LIKE $pattern $_escape';
      // "dog (Canis familiaris)" is as good a match for "dog" as "dog".
      final qualified = bind('$escaped (%');
      final exactTerms = [
        '$column = $exact COLLATE NOCASE',
        '$column LIKE $qualified $_escape',
      ];
      if (_mode == JMDictMatchMode.startsWith) {
        rank = 'CASE WHEN ${exactTerms.join(' OR ')} THEN 0 ELSE 1 END';
      } else {
        // English verbs are listed as "to eat".
        final infinitive = bind('to $keyword');
        final qualifiedInfinitive = bind('to $escaped (%');
        exactTerms
          ..add('$column = $infinitive COLLATE NOCASE')
          ..add('$column LIKE $qualifiedInfinitive $_escape');
        final prefix = bind('$escaped%');
        final word = bind('% $escaped %');
        rank =
            'CASE WHEN ${exactTerms.join(' OR ')} THEN 0'
            ' WHEN $column LIKE $prefix $_escape THEN 1'
            " WHEN (' ' || $column || ' ') LIKE $word $_escape THEN 2"
            ' ELSE 3 END';
      }
    }
    final language = _languageCondition('language');
    return 'SELECT entry_id, ($rank) * 1000000'
        ' + MIN(sense_position, 99) * 1000 + MIN(LENGTH($column), 999)'
        ' AS score FROM glosses WHERE '
        '${language == null ? '' : '$language AND '}$condition';
  }

  String? _languageCondition(String column) {
    if (filter.languages.isEmpty) return null;
    final placeholders = [
      for (final language in filter.languages) bind(language.code),
    ];
    return '$column IN (${placeholders.join(', ')})';
  }

  /// The `SELECT entry_id, score` statements of every text the keyword is
  /// compared with.
  List<String> sources() => [
    if (plan.sources.contains(MatchSource.kanji)) ...[
      _elementSource('kanji_elements', 'normalized', plan.japanese),
      // A Latin run that happens to be valid romaji, as the `n` of
      // `Nシステム`, was converted to kana. Try the unconverted text too.
      if (plan.folded != plan.japanese)
        _elementSource('kanji_elements', 'normalized', plan.folded),
    ],
    if (plan.sources.contains(MatchSource.reading))
      _elementSource('reading_elements', 'normalized', plan.japanese),
    if (plan.sources.contains(MatchSource.romaji))
      _elementSource('reading_elements', 'romaji', plan.romaji!),
    if (plan.sources.contains(MatchSource.gloss)) _glossSource(),
    if (plan.sources.contains(MatchSource.mixed)) _mixedSource(),
  ];

  /// The conditions an entry `e` has to meet to pass the filter.
  List<String> filterConditions() {
    final conditions = <String>[];
    if (filter.commonOnly) conditions.add('e.common = 1');

    final senseConditions = [
      ?_anyTag('s.parts_of_speech', filter.partOfSpeeches),
      ?_anyTag('s.fields', filter.fields),
      ?_anyTag('s.miscellaneous', filter.miscellaneous),
      ?_anyTag('s.dialects', filter.dialects),
    ];
    if (senseConditions.isNotEmpty) {
      conditions.add(
        'EXISTS (SELECT 1 FROM senses s WHERE s.entry_id = e.id'
        ' AND ${senseConditions.join(' AND ')})',
      );
    }

    final language = _languageCondition('g.language');
    if (language != null) {
      conditions.add(
        'EXISTS (SELECT 1 FROM glosses g WHERE g.entry_id = e.id'
        ' AND $language)',
      );
    }
    return conditions;
  }

  /// A condition that is true when the JSON array in [column] holds the code
  /// of any of [tags].
  String? _anyTag(String column, Set<JMDictTag> tags) {
    if (tags.isEmpty) return null;
    final terms = [
      for (final tag in tags) '$column LIKE ${bind('%"${tag.code}"%')}',
    ];
    return '(${terms.join(' OR ')})';
  }
}
