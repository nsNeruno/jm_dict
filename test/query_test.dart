import 'package:flutter_test/flutter_test.dart';
import 'package:jm_dict/jm_dict.dart';
import 'package:jm_dict/src/search/query.dart';

SearchPlan plan(
  String keyword, [
  JMDictMatchMode mode = JMDictMatchMode.contains,
]) => SearchPlan(keyword, mode);

void main() {
  group('SearchPlan', () {
    test('has nothing to look for when the keyword is blank', () {
      expect(plan('').isEmpty, isTrue);
      expect(plan('  　').isEmpty, isTrue);
    });

    test('looks romaji up in written forms, romaji and glossaries', () {
      final kensaku = plan(' Kensaku ');
      expect(kensaku.sources, {
        MatchSource.kanji,
        MatchSource.romaji,
        MatchSource.gloss,
      });
      expect(kensaku.romaji, 'kensaku');
      expect(kensaku.gloss, 'Kensaku');
      expect(kensaku.japanese, 'kensaku');
    });

    test('does not treat text with digits or symbols as romaji', () {
      expect(plan('100%').sources, {MatchSource.kanji, MatchSource.gloss});
      expect(plan('собака').sources, {MatchSource.kanji, MatchSource.gloss});
    });

    test('looks kana up in written forms and readings', () {
      for (final keyword in ['けんさく', 'ケンサク']) {
        final kana = plan(keyword);
        expect(kana.sources, {MatchSource.kanji, MatchSource.reading});
        expect(kana.japanese, 'けんさく');
      }
    });

    test('looks kanji up in written forms only', () {
      expect(plan('検索').sources, {MatchSource.kanji});
    });

    test('adds a piecewise lookup for kanji mixed with kana', () {
      final mixed = plan('たべ物');
      expect(mixed.sources, {MatchSource.kanji, MatchSource.mixed});
      expect(mixed.mixedKanjiPattern, '_%物');
      expect(mixed.mixedReadingPattern, 'たべ_%');
    });

    test('converts the romaji of a mixed keyword to kana', () {
      final prefix = plan('hige男');
      expect(prefix.japanese, 'ひげ男');
      expect(prefix.mixedKanjiPattern, '_%男');
      expect(prefix.mixedReadingPattern, 'ひげ_%');

      final suffix = plan('食べmono');
      expect(suffix.japanese, '食べもの');
      expect(suffix.mixedKanjiPattern, '食_%');
      expect(suffix.mixedReadingPattern, '_%べもの');
    });

    test('treats romaji mixed with kana as a reading', () {
      final reading = plan('kamisatoけ');
      expect(reading.japanese, 'かみさとけ');
      expect(reading.sources, {MatchSource.kanji, MatchSource.reading});
    });

    test('escapes LIKE wildcards inside mixed patterns', () {
      final mixed = plan('100%の');
      expect(mixed.mixedKanjiPattern, r'100\%_%');
      expect(mixed.mixedReadingPattern, '_%の');
    });
  });

  group('buildSearchQuery', () {
    SearchQuery build(
      String keyword, {
      JMDictMatchMode mode = JMDictMatchMode.contains,
      JMDictFilter filter = JMDictFilter.none,
      JMDictSort sort = JMDictSort.relevance,
      bool descending = false,
      int? limit,
      int? offset,
      bool countOnly = false,
    }) => buildSearchQuery(
      plan: plan(keyword, mode),
      filter: filter,
      sort: sort,
      descending: descending,
      limit: limit,
      offset: offset,
      countOnly: countOnly,
    );

    List<Object> values(SearchQuery query) => [
      for (final variable in query.variables) variable.value!,
    ];

    test('numbers one placeholder per variable', () {
      final query = build(
        'dog',
        filter: const JMDictFilter(
          languages: {SenseLanguage.eng},
          partOfSpeeches: {PartOfSpeech.n},
          commonOnly: true,
        ),
        limit: 10,
        offset: 20,
      );
      final placeholders = RegExp(r'\?(\d+)')
          .allMatches(query.sql)
          .map((match) => int.parse(match[1]!))
          .toSet();
      expect(placeholders, {
        for (var i = 1; i <= query.variables.length; i++) i,
      });
    });

    test('compares with = in exact mode', () {
      final query = build('検索', mode: JMDictMatchMode.exact);
      expect(query.sql, contains('normalized = ?1'));
      expect(query.sql, isNot(contains('LIKE')));
      expect(values(query), ['検索']);
    });

    test('anchors the pattern at the start in startsWith mode', () {
      final query = build('検索', mode: JMDictMatchMode.startsWith);
      expect(values(query), ['検索', '検索%']);
    });

    test('binds limit and offset', () {
      expect(build('検索', limit: 5).sql, endsWith('LIMIT ?4'));
      expect(build('検索', limit: 5, offset: 10).sql, endsWith('OFFSET ?5'));
      // SQLite needs a LIMIT to accept an OFFSET.
      final offsetOnly = build('検索', offset: 10);
      expect(offsetOnly.sql, endsWith('LIMIT ?4 OFFSET ?5'));
      expect(values(offsetOnly).sublist(3), [-1, 10]);
    });

    test('lists every entry passing the filter without a keyword', () {
      final query = build(
        '',
        filter: const JMDictFilter(dialects: {Dialect.ksb}),
      );
      expect(query.sql, isNot(contains('JOIN')));
      expect(query.sql, contains('s.dialects LIKE ?1'));
      expect(query.sql, endsWith('ORDER BY e.priority, e.id'));
      expect(values(query), ['%"ksb"%']);
    });

    test('quotes tag codes so that v5k does not match v5k-s', () {
      final query = build(
        '',
        filter: const JMDictFilter(partOfSpeeches: {PartOfSpeech.v5k}),
      );
      expect(values(query), ['%"v5k"%']);
    });

    test('restricts glossaries to the languages of the filter', () {
      final query = build(
        'dog',
        filter: const JMDictFilter(languages: {SenseLanguage.eng}),
      );
      expect(query.sql, contains('FROM glosses WHERE language IN ('));
      expect(query.sql, contains('g.language IN ('));
    });

    test('reverses every ordering term when descending', () {
      final query = build(
        '検索',
        sort: JMDictSort.entrySequence,
        descending: true,
      );
      expect(query.sql, endsWith('ORDER BY e.id DESC'));
    });

    test('counts distinct entries', () {
      final query = build('検索', countOnly: true);
      expect(query.sql, startsWith('SELECT COUNT(*) AS c FROM entries e'));
      expect(query.sql, contains('SELECT DISTINCT entry_id'));
      expect(query.sql, isNot(contains('ORDER BY')));
    });
  });
}
