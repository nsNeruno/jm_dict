@Tags(['network'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jm_dict/jm_dict.dart';

import 'support.dart';

/// Downloads the current dictionary from [JMDict.defaultArchiveUri].
///
/// Skipped by default, see `dart_test.yaml`. Run it before a release with
///
///     flutter test --run-skipped --tags network
///
/// It tells whether the endpoint still works, whether the import still
/// understands the file as it is published today, and whether JMdict has
/// gained tags the enums do not know yet.
void main() {
  final dictionary = JMDict();
  late Directory directory;
  final events = <JMDictProgress>[];

  setUpAll(() async {
    directory = createTempDirectory();
    await dictionary.initFromNetwork(
      timeout: const Duration(seconds: 30),
      directory: directory,
      onProgress: events.add,
    );
  });

  tearDownAll(() async {
    await dictionary.close();
    deleteTempDirectory(directory);
  });

  test('downloads and imports the published file', () {
    final info = dictionary.info!;
    printOnFailure('$info');
    expect(info.entryCount, greaterThan(190000));
    // The file is regenerated daily.
    expect(
      DateTime.now().difference(info.dictionaryDate!).inDays,
      lessThan(30),
    );
  });

  test('reports the progress of the download', () {
    final last = events.last;
    expect(last.stage, JMDictImportStage.done);
    expect(last.entriesProcessed, dictionary.entryCount);
    expect(last.totalBytes, greaterThan(15 * 1024 * 1024));
    expect(last.bytesRead, last.totalBytes);
    final fractions = [for (final event in events) ?event.fraction];
    expect(fractions, [...fractions]..sort(), reason: 'never moves backwards');
    expect(fractions.length, greaterThan(10));
  });

  test('finds words in the imported file', () async {
    Future<List<int>> find(String keyword) async =>
        idsOf(await dictionary.search(keyword: keyword, limit: 5));

    expect((await find('kensaku')).first, Sample.search);
    expect((await find('検索')).first, Sample.search);
    expect((await find('tabe物')).first, Sample.food);
    expect((await find('dog')).first, Sample.dog);
  });

  test('knows every coded value of the published file', () {
    expect(
      unknownCodes('${directory.path}/jm_dict.sqlite'),
      isEmpty,
      reason: 'JMdict uses values that have to be added to lib/src/enums.dart',
    );
  });
}
