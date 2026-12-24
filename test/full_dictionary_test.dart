@Tags(['full'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jm_dict/jm_dict.dart';

import 'support.dart';

/// The dictionary the example app ships with.
final File archive = File('example/assets/raw/JMdict.gz');

void main() {
  final dictionary = JMDict();
  late Directory directory;

  setUpAll(() async {
    directory = createTempDirectory();
    await dictionary.initFromFile(xmlFile: archive, directory: directory);
  });

  tearDownAll(() async {
    await dictionary.close();
    deleteTempDirectory(directory);
  });

  Future<List<int>> find(
    String keyword, {
    JMDictFilter filter = JMDictFilter.none,
    JMDictMatchMode matchMode = JMDictMatchMode.contains,
    int limit = 5,
  }) async => idsOf(
    await dictionary.search(
      keyword: keyword,
      filter: filter,
      matchMode: matchMode,
      limit: limit,
    ),
  );

  const english = JMDictFilter(languages: {SenseLanguage.eng});

  test('imports every entry of the file', () async {
    final info = dictionary.info!;
    expect(info.entryCount, greaterThan(190000));
    expect(info.dictionaryDate, isNotNull);
    expect(info.languages, isNull);
    expect(await dictionary.count(filter: english), info.entryCount);
  });

  test('about one entry in nine is common', () async {
    final common = await dictionary.count(
      filter: const JMDictFilter(commonOnly: true),
    );
    expect(dictionary.entryCount / common, closeTo(9, 1.5));
  });

  test('finds words by reading, written form and meaning', () async {
    expect((await find('kensaku')).first, Sample.search);
    expect((await find('けんさく')).first, Sample.search);
    expect((await find('検索')).first, Sample.search);
    expect((await find('dog', filter: english)).first, Sample.dog);
    expect(await find('eat', filter: english), contains(Sample.eat));
    expect(await find('Essen', limit: 20), contains(Sample.food));
  });

  test('finds words typed in mixed scripts', () async {
    expect((await find('tabe物')).first, Sample.food);
    expect((await find('たべ物')).first, Sample.food);
    expect((await find('食べmono')).first, Sample.food);
    expect((await find('Tシャツ')).first, Sample.tShirt);
  });

  test('every coded value of the file is known to the enums', () {
    // This also catches entities the import failed to decode, which would be
    // stored as "&n;" instead of "n".
    expect(unknownCodes('${directory.path}/jm_dict.sqlite'), isEmpty);
  });

  test('entries found through a filter carry the tag', () async {
    for (final dialect in Dialect.values) {
      final entries = await dictionary.search(
        keyword: '',
        filter: JMDictFilter(dialects: {dialect}),
        limit: 3,
      );
      for (final entry in entries) {
        expect(
          entry.senseElements.any(
            (sense) => sense.dialects?.contains(dialect) ?? false,
          ),
          isTrue,
          reason: '${entry.entrySequence} lacks $dialect',
        );
      }
    }
  });

  test('pages through a large result without gaps or repeats', () async {
    const filter = JMDictFilter(partOfSpeeches: {PartOfSpeech.v5k});
    final total = await dictionary.count(filter: filter);
    expect(total, greaterThan(800));

    final seen = <int>{};
    for (var offset = 0; offset < total; offset += 400) {
      final page = await dictionary.search(
        keyword: '',
        filter: filter,
        sort: JMDictSort.reading,
        limit: 400,
        offset: offset,
      );
      expect(seen.intersection(idsOf(page).toSet()), isEmpty);
      seen.addAll(idsOf(page));
      for (final entry in page) {
        expect(
          entry.senseElements.any(
            (sense) =>
                sense.partOfSpeeches?.contains(PartOfSpeech.v5k) ?? false,
          ),
          isTrue,
        );
      }
    }
    expect(seen, hasLength(total));
  });
}
