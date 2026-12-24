import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jm_dict/jm_dict.dart';

import 'support.dart';

/// Serves [assets] the way the bundle of an app would.
class FakeAssetBundle extends CachingAssetBundle {
  FakeAssetBundle(this.assets);

  final Map<String, Uint8List> assets;

  @override
  Future<ByteData> load(String key) async {
    final bytes = assets[key];
    if (bytes == null) throw FlutterError('Unable to load asset: "$key".');
    return ByteData.sublistView(bytes);
  }
}

const JMDictFilter english = JMDictFilter(languages: {SenseLanguage.eng});

void main() {
  final dictionary = JMDict();
  late Directory directory;

  Future<List<int>> find(
    String keyword, {
    JMDictMatchMode matchMode = JMDictMatchMode.contains,
    JMDictFilter filter = JMDictFilter.none,
    JMDictSort sort = JMDictSort.relevance,
    bool descending = false,
    int? limit,
    int? offset,
  }) async => idsOf(
    await dictionary.search(
      keyword: keyword,
      matchMode: matchMode,
      filter: filter,
      sort: sort,
      descending: descending,
      limit: limit,
      offset: offset,
    ),
  );

  setUp(() => directory = createTempDirectory());

  tearDown(() async {
    await dictionary.close();
    deleteTempDirectory(directory);
  });

  group('before initialization', () {
    test('reports an empty dictionary', () {
      expect(dictionary.isInitialized, isFalse);
      expect(dictionary.isLoading, isFalse);
      expect(dictionary.isEmpty, isTrue);
      expect(dictionary.isNotEmpty, isFalse);
      expect(dictionary.entryCount, 0);
      expect(dictionary.info, isNull);
    });

    test('rejects searches and updates', () {
      expect(() => dictionary.search(keyword: 'a'), throwsStateError);
      expect(() => dictionary.count(keyword: 'a'), throwsStateError);
      expect(() => dictionary.getEntry(1), throwsStateError);
      expect(() => dictionary.update(), throwsStateError);
      expect(() => dictionary.clear(), throwsStateError);
    });

    test('close does nothing', () async {
      await dictionary.close();
      expect(dictionary.isInitialized, isFalse);
    });
  });

  group('open', () {
    test('creates an empty database', () async {
      final nested = Directory('${directory.path}/a/b');
      await dictionary.open(directory: nested);
      expect(dictionary.isInitialized, isTrue);
      expect(dictionary.isEmpty, isTrue);
      expect(File('${nested.path}/jm_dict.sqlite').existsSync(), isTrue);
      expect(await dictionary.search(keyword: 'inu'), isEmpty);
    });

    test('finds the dictionary of an earlier run', () async {
      await dictionary.initFromFile(xmlFile: sampleFile, directory: directory);
      final imported = dictionary.info!;
      await dictionary.close();
      expect(dictionary.isEmpty, isTrue);

      await dictionary.open(directory: directory);
      expect(dictionary.entryCount, sampleIds.length);
      expect(dictionary.info!.importedAt, imported.importedAt);
      expect(await find('検索', matchMode: JMDictMatchMode.exact), [
        Sample.search,
      ]);
    });

    test('is idempotent but refuses another directory', () async {
      await dictionary.open(directory: directory);
      await dictionary.open(directory: directory);
      await dictionary.open();
      final other = createTempDirectory();
      addTearDown(() => deleteTempDirectory(other));
      expect(() => dictionary.open(directory: other), throwsStateError);
    });
  });

  group('importing', () {
    test('reads the plain XML file', () async {
      await dictionary.initFromFile(xmlFile: sampleFile, directory: directory);
      expect(dictionary.isInitialized, isTrue);
      expect(dictionary.isNotEmpty, isTrue);
      expect(dictionary.entryCount, sampleIds.length);

      final info = dictionary.info!;
      expect(info.entryCount, sampleIds.length);
      expect(info.dictionaryDate, DateTime(2021, 9, 17));
      expect(info.languages, isNull);
      expect(info.commonOnly, isFalse);
      expect(
        DateTime.now().toUtc().difference(info.importedAt).inMinutes,
        lessThan(5),
      );
    });

    test('reads the gzip-compressed file', () async {
      final archive = File('${directory.path}/JMdict.gz')
        ..writeAsBytesSync(gzip.encode(sampleFile.readAsBytesSync()));
      await dictionary.initFromFile(xmlFile: archive, directory: directory);
      expect(dictionary.entryCount, sampleIds.length);
      expect(await find('検索', matchMode: JMDictMatchMode.exact), [
        Sample.search,
      ]);
    });

    test('reads an asset', () async {
      final bundle = FakeAssetBundle({
        'assets/JMdict.gz': Uint8List.fromList(
          gzip.encode(sampleFile.readAsBytesSync()),
        ),
      });
      await dictionary.initFromAsset(
        assetPath: 'assets/JMdict.gz',
        bundle: bundle,
        directory: directory,
      );
      expect(dictionary.entryCount, sampleIds.length);
    });

    test('reports a missing asset', () async {
      await expectLater(
        dictionary.initFromAsset(
          assetPath: 'assets/missing.gz',
          bundle: FakeAssetBundle({}),
          directory: directory,
        ),
        throwsA(isA<JMDictException>()),
      );
      expect(dictionary.isLoading, isFalse);
      expect(dictionary.isEmpty, isTrue);
    });

    test('reports a missing file', () async {
      await expectLater(
        dictionary.initFromFile(
          xmlFile: File('${directory.path}/missing.xml'),
          directory: directory,
        ),
        throwsA(
          isA<JMDictException>().having(
            (error) => error.message,
            'message',
            contains('does not exist'),
          ),
        ),
      );
      expect(dictionary.isEmpty, isTrue);
    });

    test('reports progress from preparing to done', () async {
      final events = <JMDictProgress>[];
      await dictionary.initFromFile(
        xmlFile: sampleFile,
        directory: directory,
        onProgress: events.add,
      );
      expect(events.first.stage, JMDictImportStage.preparing);
      expect(events.first.fraction, isNull);
      expect(
        events.map((event) => event.stage),
        contains(JMDictImportStage.importing),
      );
      final last = events.last;
      expect(last.stage, JMDictImportStage.done);
      expect(last.entriesProcessed, sampleIds.length);
      expect(last.totalBytes, sampleFile.lengthSync());
      expect(last.bytesRead, sampleFile.lengthSync());
      expect(last.fraction, 1.0);
      final stages = [for (final event in events) event.stage.index];
      expect(stages, [...stages]..sort(), reason: 'stages only move forward');
    });

    test('does not import again unless forced', () async {
      await dictionary.initFromFile(xmlFile: sampleFile, directory: directory);
      final first = dictionary.info!.importedAt;

      await dictionary.initFromFile(
        xmlFile: File('${directory.path}/missing.xml'),
        options: const JMDictImportOptions(commonOnly: true),
      );
      expect(dictionary.info!.importedAt, first);
      expect(dictionary.entryCount, sampleIds.length);

      await dictionary.initFromFile(
        xmlFile: sampleFile,
        forceUpdate: true,
        options: const JMDictImportOptions(commonOnly: true),
      );
      expect(dictionary.info!.importedAt.isAfter(first), isTrue);
      expect(dictionary.entryCount, commonSampleIds.length);
    });

    test('shares one import between concurrent calls', () async {
      final events = <JMDictProgress>[];
      final first = dictionary.initFromFile(
        xmlFile: sampleFile,
        directory: directory,
        onProgress: events.add,
      );
      final second = dictionary.initFromFile(
        xmlFile: sampleFile,
        directory: directory,
        onProgress: events.add,
      );
      await Future.wait([first, second]);
      expect(dictionary.entryCount, sampleIds.length);
      expect(
        events.where((event) => event.stage == JMDictImportStage.done),
        hasLength(1),
      );
    });

    test('keeps the current content when an import fails', () async {
      await dictionary.initFromFile(xmlFile: sampleFile, directory: directory);
      final before = dictionary.info!.importedAt;
      final bogus = File('${directory.path}/bogus.xml')
        ..writeAsStringSync('<html><body>Not found</body></html>');

      await expectLater(
        dictionary.initFromFile(xmlFile: bogus, forceUpdate: true),
        throwsA(
          isA<JMDictException>().having(
            (error) => error.message,
            'message',
            contains('not a JMdict XML file'),
          ),
        ),
      );
      expect(dictionary.isLoading, isFalse);
      expect(dictionary.info!.importedAt, before);
      expect(dictionary.entryCount, sampleIds.length);
      expect(await find('検索', matchMode: JMDictMatchMode.exact), [
        Sample.search,
      ]);
    });

    test('rejects a corrupt archive', () async {
      final corrupt = File('${directory.path}/corrupt.gz')
        ..writeAsBytesSync([0x1f, 0x8b, 0x08, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9]);
      await expectLater(
        dictionary.initFromFile(xmlFile: corrupt, directory: directory),
        throwsA(isA<JMDictException>()),
      );
      expect(dictionary.isEmpty, isTrue);
    });
  });

  group('import options', () {
    test('languages keeps the senses of these languages only', () async {
      await dictionary.initFromFile(
        xmlFile: sampleFile,
        directory: directory,
        options: const JMDictImportOptions(languages: {SenseLanguage.eng}),
      );
      expect(dictionary.entryCount, sampleIds.length);
      expect(dictionary.info!.languages, {SenseLanguage.eng});

      final eat = (await dictionary.getEntry(Sample.eat))!;
      expect(eat.senseElements, hasLength(2));
      expect(
        eat.senseElements
            .expand((sense) => sense.glossaries)
            .map((glossary) => glossary.language),
        everyElement(SenseLanguage.eng),
      );
      expect(await find('essen'), isEmpty);
      expect(await find('to eat', matchMode: JMDictMatchMode.exact), [
        Sample.eat,
      ]);
    });

    test('languages skips entries without a sense in them', () async {
      await dictionary.initFromFile(
        xmlFile: sampleFile,
        directory: directory,
        options: const JMDictImportOptions(languages: {SenseLanguage.ger}),
      );
      expect(dictionary.entryCount, germanSampleIds.length);
      expect(
        (await find(
          '',
          filter: const JMDictFilter(languages: {SenseLanguage.ger}),
        )).toSet(),
        germanSampleIds,
      );
      expect(await dictionary.getEntry(1021980), isNull);
      // JMdict states the part of speech on the English senses only.
      final eat = (await dictionary.getEntry(Sample.eat))!;
      expect(
        eat.senseElements.map((sense) => sense.partOfSpeeches),
        everyElement(isNull),
      );
    });

    test('commonOnly keeps the entries marked "(P)"', () async {
      await dictionary.initFromFile(
        xmlFile: sampleFile,
        directory: directory,
        options: const JMDictImportOptions(commonOnly: true),
      );
      expect(dictionary.entryCount, commonSampleIds.length);
      expect(dictionary.info!.commonOnly, isTrue);
      expect(await find('kensaku'), [Sample.search, Sample.searchCriteria]);
    });

    test('an import that keeps nothing fails', () async {
      await expectLater(
        dictionary.initFromFile(
          xmlFile: sampleFile,
          directory: directory,
          options: const JMDictImportOptions(languages: {SenseLanguage.kor}),
        ),
        throwsA(
          isA<JMDictException>().having(
            (error) => error.message,
            'message',
            contains('import options'),
          ),
        ),
      );
      expect(dictionary.isEmpty, isTrue);
    });
  });

  group('network', () {
    late HttpServer server;
    late Uint8List archive;
    var requests = 0;

    Uri address(String path) =>
        Uri.parse('http://127.0.0.1:${server.port}/$path');

    setUp(() async {
      requests = 0;
      archive = Uint8List.fromList(gzip.encode(sampleFile.readAsBytesSync()));
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        requests++;
        final response = request.response;
        if (request.uri.path == '/JMdict.gz') {
          response
            ..headers.contentType = ContentType('application', 'gzip')
            ..contentLength = archive.length
            ..add(archive);
        } else if (request.uri.path == '/JMdict') {
          response.add(sampleFile.readAsBytesSync());
        } else {
          response.statusCode = HttpStatus.notFound;
        }
        await response.close();
      });
    });

    tearDown(() => server.close(force: true));

    test('initFromNetwork downloads and imports the archive', () async {
      final events = <JMDictProgress>[];
      await dictionary.initFromNetwork(
        archiveUri: address('JMdict.gz'),
        timeout: const Duration(seconds: 30),
        directory: directory,
        onProgress: events.add,
      );
      expect(dictionary.entryCount, sampleIds.length);
      expect(events.last.stage, JMDictImportStage.done);
      expect(events.last.totalBytes, archive.length);
      expect(events.last.bytesRead, archive.length);
      expect(requests, 1);
    });

    test('initFromNetwork accepts an uncompressed file', () async {
      await dictionary.initFromNetwork(
        archiveUri: address('JMdict'),
        directory: directory,
      );
      expect(dictionary.entryCount, sampleIds.length);
    });

    test(
      'initFromNetwork does not download when a dictionary exists',
      () async {
        await dictionary.initFromFile(
          xmlFile: sampleFile,
          directory: directory,
        );
        await dictionary.initFromNetwork(archiveUri: address('JMdict.gz'));
        expect(requests, 0);
      },
    );

    test('initFromNetwork reports an HTTP error', () async {
      await expectLater(
        dictionary.initFromNetwork(
          archiveUri: address('missing'),
          directory: directory,
        ),
        throwsA(
          isA<JMDictException>().having(
            (error) => error.message,
            'message',
            contains('404'),
          ),
        ),
      );
      expect(dictionary.isEmpty, isTrue);
    });

    test('update replaces the content and keeps the import options', () async {
      await dictionary.initFromFile(
        xmlFile: sampleFile,
        directory: directory,
        options: const JMDictImportOptions(commonOnly: true),
      );
      final before = dictionary.info!.importedAt;

      await dictionary.update(archiveUri: address('JMdict.gz'));
      expect(requests, 1);
      expect(dictionary.info!.importedAt.isAfter(before), isTrue);
      expect(dictionary.info!.commonOnly, isTrue);
      expect(dictionary.entryCount, commonSampleIds.length);

      await dictionary.update(
        archiveUri: address('JMdict.gz'),
        options: const JMDictImportOptions(),
      );
      expect(dictionary.info!.commonOnly, isFalse);
      expect(dictionary.entryCount, sampleIds.length);
    });

    test('a failed update keeps the content', () async {
      await dictionary.initFromFile(xmlFile: sampleFile, directory: directory);
      await expectLater(
        dictionary.update(archiveUri: address('missing')),
        throwsA(isA<JMDictException>()),
      );
      expect(dictionary.entryCount, sampleIds.length);
    });

    test('update refuses to run next to another import', () async {
      await dictionary.open(directory: directory);
      final started = Completer<void>();
      final running = dictionary.initFromFile(
        xmlFile: sampleFile,
        onProgress: (_) {
          if (!started.isCompleted) started.complete();
        },
      );
      await started.future;
      expect(dictionary.isLoading, isTrue);
      expect(
        () => dictionary.update(archiveUri: address('JMdict.gz')),
        throwsStateError,
      );
      expect(() => dictionary.clear(), throwsStateError);
      await running;
      expect(dictionary.isLoading, isFalse);
    });
  });

  group('search', () {
    setUp(
      () => dictionary.initFromFile(xmlFile: sampleFile, directory: directory),
    );

    group('by script', () {
      test('romaji matches the romanised reading', () async {
        // Exact matches first, the common word before the rare one, then the
        // longer word that merely begins with the keyword.
        expect(await find('kensaku'), [
          Sample.search,
          Sample.planning,
          Sample.searchCriteria,
        ]);
        expect(await find('KENSAKU'), [
          Sample.search,
          Sample.planning,
          Sample.searchCriteria,
        ]);
      });

      test('hiragana and katakana match the reading alike', () async {
        const expected = [
          Sample.search,
          Sample.planning,
          Sample.searchCriteria,
        ];
        expect(await find('けんさく'), expected);
        expect(await find('ケンサク'), expected);
        // ティーシャツ is stored in katakana.
        expect(await find('てぃーしゃつ'), [Sample.tShirt]);
      });

      test('kanji match the written form', () async {
        expect(await find('検索'), [Sample.search, Sample.searchCriteria]);
        expect(await find('食べ'), [Sample.food, Sample.eat]);
      });

      test('other text matches the glossaries', () async {
        expect(await find('search', filter: english), [
          Sample.search,
          Sample.searchCriteria,
        ]);
        // "dog (Canis (lupus) familiaris)" counts as the word itself, "the
        // Dog (…)" only contains it.
        expect(await find('dog'), [Sample.dog, Sample.zodiacDog]);
        // German: "Essen" is the third sense of 食べ物, "essen" the sixth of
        // 食べる.
        expect(await find('essen'), [Sample.food, Sample.eat]);
        expect(await find('T-shirt'), [Sample.tShirt]);
      });

      test('"to" infinitives count as the verb itself', () async {
        expect(await find('eat', filter: english), [Sample.eat]);
      });

      test('full-width and half-width letters are interchangeable', () async {
        for (final keyword in ['Tシャツ', 'tシャツ', 'Ｔシャツ', 'ｔしゃつ']) {
          expect(await find(keyword), [Sample.tShirt], reason: keyword);
        }
      });

      test('LIKE wildcards in the keyword are taken literally', () async {
        expect(await find('%'), isEmpty);
        expect(await find('_'), isEmpty);
        expect(await find('k_nsaku'), isEmpty);
      });
    });

    group('with mixed scripts', () {
      test('romaji followed by kanji', () async {
        expect(await find('tabe物'), [Sample.food]);
      });

      test('kana followed by kanji', () async {
        expect(await find('たべ物'), [Sample.food]);
        expect(await find('タベ物'), [Sample.food]);
      });

      test('kanji followed by romaji', () async {
        expect(await find('食べmono'), [Sample.food]);
        expect(await find('検saku'), [Sample.search, Sample.searchCriteria]);
      });

      test('romaji followed by kana is a reading', () async {
        expect(await find('kenさく'), [
          Sample.search,
          Sample.planning,
          Sample.searchCriteria,
        ]);
        expect(await find('oちゃ'), [Sample.tea]);
      });

      test('the kana have to be read where they are written', () async {
        // 食べ物 is read たべもの: もの does not come before 食.
        expect(await find('mono食'), isEmpty);
        expect(await find('hige男'), isEmpty);
      });

      test('respects the match mode', () async {
        expect(await find('ken索', matchMode: JMDictMatchMode.exact), [
          Sample.search,
        ]);
        expect(await find('ken索', matchMode: JMDictMatchMode.startsWith), [
          Sample.search,
          Sample.searchCriteria,
        ]);
        expect(
          await find('saku条件', matchMode: JMDictMatchMode.startsWith),
          isEmpty,
        );
        expect(await find('saku条件'), [Sample.searchCriteria]);
      });
    });

    group('match mode', () {
      test('exact', () async {
        expect(await find('inu', matchMode: JMDictMatchMode.exact), [
          Sample.dog,
          Sample.zodiacDog,
        ]);
        expect(await find('イヌ', matchMode: JMDictMatchMode.exact), [
          Sample.dog,
          Sample.zodiacDog,
        ]);
        expect(await find('検索', matchMode: JMDictMatchMode.exact), [
          Sample.search,
        ]);
        expect(await find('FOOD', matchMode: JMDictMatchMode.exact), [
          Sample.food,
        ]);
        expect(await find('ken', matchMode: JMDictMatchMode.exact), isEmpty);
        expect(await find('dog', matchMode: JMDictMatchMode.exact), isEmpty);
      });

      test('startsWith', () async {
        // けんだい is the second reading of こぶし大.
        expect(await find('ken', matchMode: JMDictMatchMode.startsWith), [
          Sample.search,
          Sample.searchCriteria,
          Sample.fistSized,
          Sample.planning,
        ]);
        expect(
          await find('さく', matchMode: JMDictMatchMode.startsWith),
          isEmpty,
        );
        expect(await find('dog', matchMode: JMDictMatchMode.startsWith), [
          Sample.dog,
        ]);
      });

      test('contains', () async {
        expect(await find('さく'), [
          Sample.search,
          Sample.searchCriteria,
          Sample.planning,
          2100220, // 蕭索 [しょうさく]
        ]);
      });
    });

    group('filter', () {
      test('lists the matching entries without a keyword', () async {
        expect(
          await find('', filter: const JMDictFilter(dialects: {Dialect.ksb})),
          [Sample.omoroi],
        );
        expect(
          await find('', filter: const JMDictFilter(fields: {SenseField.comp})),
          [Sample.searchCriteria, 2314760],
        );
        expect(
          await find(
            '',
            filter: const JMDictFilter(
              miscellaneous: {SenseMiscellaneous.on_mim},
            ),
          ),
          [1013230],
        );
        expect(
          await find(
            '',
            filter: const JMDictFilter(partOfSpeeches: {PartOfSpeech.v1}),
          ),
          [Sample.eat],
        );
      });

      test('any value of a criterion is enough', () async {
        expect(
          await find(
            '',
            filter: const JMDictFilter(
              partOfSpeeches: {PartOfSpeech.v1, PartOfSpeech.adj_i},
            ),
          ),
          [Sample.eat, Sample.omoroi],
        );
      });

      test('all criteria have to be met by one sense', () async {
        expect(
          await find(
            '',
            filter: const JMDictFilter(
              partOfSpeeches: {PartOfSpeech.adj_i},
              dialects: {Dialect.ksb},
            ),
          ),
          [Sample.omoroi],
        );
        expect(
          await find(
            '',
            filter: const JMDictFilter(
              partOfSpeeches: {PartOfSpeech.v1},
              dialects: {Dialect.ksb},
            ),
          ),
          isEmpty,
        );
      });

      test('commonOnly keeps the entries marked "(P)"', () async {
        final common = await dictionary.search(
          keyword: '',
          filter: const JMDictFilter(commonOnly: true),
        );
        expect(idsOf(common).toSet(), commonSampleIds);
        expect(common.map((entry) => entry.isCommon), everyElement(isTrue));
        expect(
          await find('kensaku', filter: const JMDictFilter(commonOnly: true)),
          [Sample.search, Sample.searchCriteria],
        );
      });

      test('narrows a keyword search', () async {
        // 検索 and 建策 are suru verbs, 検索条件 is not.
        expect(
          await find(
            'kensaku',
            filter: const JMDictFilter(partOfSpeeches: {PartOfSpeech.vs}),
          ),
          [Sample.search, Sample.planning],
        );
      });

      test('languages restricts glossaries, entries and senses', () async {
        const german = JMDictFilter(languages: {SenseLanguage.ger});
        expect(await find('essen', filter: english), isEmpty);
        expect(await find('essen', filter: german), [Sample.food, Sample.eat]);

        final entries = await dictionary.search(keyword: '', filter: german);
        expect(idsOf(entries).toSet(), germanSampleIds);
        for (final entry in entries) {
          expect(entry.senseElements, isNotEmpty);
          expect(
            entry.senseElements
                .expand((sense) => sense.glossaries)
                .map((glossary) => glossary.languageCode),
            everyElement('ger'),
          );
        }
      });

      test('an empty keyword without a filter finds nothing', () async {
        expect(await find(''), isEmpty);
        expect(await find('   '), isEmpty);
      });
    });

    group('sort', () {
      test('frequency puts frequently used words first', () async {
        expect(await find('kensaku', sort: JMDictSort.frequency), [
          Sample.search, // nf15
          Sample.searchCriteria, // spec1
          Sample.planning, // not listed
        ]);
      });

      test('reading follows the kana order', () async {
        expect(await find('kensaku', sort: JMDictSort.reading), [
          Sample.planning,
          Sample.search,
          Sample.searchCriteria,
        ]);
        // いぬ, おちゃ, たべもの, たべる, ティーシャツ (as てぃーしゃつ), よろよろ
        expect(
          await find(
            '',
            filter: const JMDictFilter(
              partOfSpeeches: {PartOfSpeech.n, PartOfSpeech.v1},
              commonOnly: true,
              languages: {SenseLanguage.fre},
            ),
            sort: JMDictSort.reading,
          ),
          [Sample.dog, Sample.tea, Sample.food, Sample.eat, Sample.tShirt],
        );
      });

      test('entrySequence follows the file', () async {
        expect(await find('kensaku', sort: JMDictSort.entrySequence), [
          Sample.planning,
          Sample.search,
          Sample.searchCriteria,
        ]);
      });

      test('descending reverses the order', () async {
        expect(
          await find(
            'kensaku',
            sort: JMDictSort.entrySequence,
            descending: true,
          ),
          [Sample.searchCriteria, Sample.search, Sample.planning],
        );
        expect(await find('kensaku', descending: true), [
          Sample.searchCriteria,
          Sample.planning,
          Sample.search,
        ]);
      });
    });

    group('paging', () {
      const common = JMDictFilter(commonOnly: true);
      final ordered = commonSampleIds.toList()..sort();

      test('limit caps the number of entries', () async {
        expect(
          await find(
            '',
            filter: common,
            sort: JMDictSort.entrySequence,
            limit: 4,
          ),
          ordered.sublist(0, 4),
        );
        expect(await find('', filter: common, limit: 0), isEmpty);
      });

      test('offset skips entries', () async {
        expect(
          await find(
            '',
            filter: common,
            sort: JMDictSort.entrySequence,
            limit: 4,
            offset: 4,
          ),
          ordered.sublist(4, 8),
        );
        expect(
          await find(
            '',
            filter: common,
            sort: JMDictSort.entrySequence,
            offset: 8,
          ),
          ordered.sublist(8),
        );
        expect(await find('', filter: common, offset: 100), isEmpty);
      });

      test('negative values are rejected', () {
        expect(
          () => dictionary.search(keyword: 'a', limit: -1),
          throwsRangeError,
        );
        expect(
          () => dictionary.search(keyword: 'a', offset: -1),
          throwsRangeError,
        );
      });
    });

    group('count', () {
      test('agrees with search', () async {
        expect(await dictionary.count(keyword: 'kensaku'), 3);
        expect(
          await dictionary.count(
            keyword: 'ken',
            matchMode: JMDictMatchMode.startsWith,
          ),
          4,
        );
        expect(
          await dictionary.count(filter: const JMDictFilter(commonOnly: true)),
          commonSampleIds.length,
        );
        expect(
          await dictionary.count(
            keyword: 'kensaku',
            filter: const JMDictFilter(commonOnly: true),
          ),
          2,
        );
        expect(await dictionary.count(keyword: 'hige男'), 0);
      });

      test('counts an entry once however often it matches', () async {
        // 犬 matches "inu" through いぬ and through イヌ.
        expect(await dictionary.count(keyword: 'inu'), 2);
      });

      test('is zero without keyword and filter', () async {
        expect(await dictionary.count(), 0);
      });
    });
  });

  group('entries', () {
    setUp(
      () => dictionary.initFromFile(xmlFile: sampleFile, directory: directory),
    );

    Future<JMDictEntry> entry(int sequence) async =>
        (await dictionary.getEntry(sequence))!;

    test('getEntry returns null for an unknown sequence number', () async {
      expect(await dictionary.getEntry(42), isNull);
    });

    test('kanji elements', () async {
      final eat = await entry(Sample.eat);
      expect(eat.entrySequence, Sample.eat);
      expect(eat.isCommon, isTrue);
      expect(eat.toString(), '食べる (たべる)');

      final [first, second] = eat.kanjiElements!.toList();
      expect(first.element, '食べる');
      expect(first.toString(), '食べる');
      expect(first.information, isNull);
      expect(first.priorities, {
        ReadingPriority.ichi1,
        ReadingPriority.news2,
        ReadingPriority.nf,
      });
      expect(first.frequencyOfUseRanking, 25);
      expect(first.isCommon, isTrue);

      expect(second.element, '喰べる');
      expect(second.information, {KanjiInfo.iK});
      expect(second.priorities, isNull);
      expect(second.frequencyOfUseRanking, isNull);
      expect(second.isCommon, isFalse);

      expect((await entry(2100220)).kanjiElements!.single.information, {
        KanjiInfo.oK,
      });
    });

    test('entries written in kana have no kanji elements', () async {
      final omoroi = await entry(Sample.omoroi);
      expect(omoroi.kanjiElements, isNull);
      expect(omoroi.isCommon, isFalse);
      expect(omoroi.toString(), 'おもろい');
    });

    test('reading elements', () async {
      final [hiragana, katakana] = (await entry(Sample.dog)).readingElements
          .toList();
      expect(hiragana.element, 'いぬ');
      expect(hiragana.romaji, 'inu');
      expect(hiragana.noKanji, isFalse);
      expect(hiragana.frequencyOfUseRanking, 3);
      expect(hiragana.isCommon, isTrue);
      expect(hiragana.readingRestrictions, isNull);
      expect(hiragana.information, isNull);
      expect(katakana.element, 'イヌ');
      expect(katakana.romaji, 'inu');
      expect(katakana.noKanji, isTrue);
      expect(katakana.priorities, isNull);

      final restricted = (await entry(Sample.fistSized)).readingElements.last;
      expect(restricted.element, 'けんだい');
      expect(restricted.readingRestrictions, {'拳大'});

      expect((await entry(2395610)).readingElements.single.information, {
        ReadingInfo.ik,
      });
    });

    test('senses and their coded values', () async {
      final eat = await entry(Sample.eat);
      expect(eat.senseElements, hasLength(13));
      final first = eat.senseElements.first;
      expect(first.partOfSpeeches, {PartOfSpeech.v1, PartOfSpeech.vt});
      expect(first.fields, isNull);
      expect(first.isGeneral, isTrue);
      expect(first.glossaries.single.text, 'to eat');
      expect(first.glossaries.single.language, SenseLanguage.eng);
      expect(first.glossaries.single.languageCode, 'eng');
      expect(first.glossaries.single.type, isNull);

      final omoroi = (await entry(Sample.omoroi)).senseElements.first;
      expect(omoroi.partOfSpeeches, {PartOfSpeech.adj_i});
      expect(omoroi.dialects, {Dialect.ksb});
      expect(omoroi.crossReferences, {'面白い・1'});
      expect(omoroi.glossaries.map((glossary) => glossary.text), [
        'interesting',
        'fascinating',
        'intriguing',
        'enthralling',
      ]);

      final criteria = (await entry(Sample.searchCriteria)).senseElements.first;
      expect(criteria.fields, {SenseField.comp});
      expect(criteria.isGeneral, isFalse);

      final tea = (await entry(Sample.tea)).senseElements.first;
      expect(tea.miscellaneous, {SenseMiscellaneous.pol});
    });

    test('restrictions, antonyms and remarks', () async {
      expect((await entry(2777070)).senseElements.first.kanjiRestrictions, {
        '八つ子',
      });
      expect((await entry(2395720)).senseElements.last.readingRestrictions, {
        'ホルド',
      });
      expect((await entry(2839270)).senseElements.single.antonyms, {'オフレコ'});
      expect((await entry(1021980)).senseElements.single.information, {
        'also written as 伊蘭',
      });
    });

    test('glossary types', () async {
      final [plain, literal] = (await entry(2581090))
          .senseElements
          .single
          .glossaries
          .toList();
      expect(plain.type, isNull);
      expect(literal.type, GlossaryType.lit);
      expect(literal.text, 'divorce drama');
      expect(literal.toString(), 'eng divorce drama');
    });

    test('loanword sources', () async {
      final [russian, english] = (await entry(1053260))
          .senseElements
          .first
          .languageSources!
          .toList();
      expect(russian.language, SenseLanguage.rus);
      expect(russian.source, 'kombinat');
      expect(russian.type, SourceLanguageType.part);
      expect(russian.isWasei, isFalse);
      expect(russian.toString(), '(rus) kombinat');
      expect(english.language, SenseLanguage.eng);
      expect(english.source, 'campaign');

      final german = (await entry(2445420))
          .senseElements
          .single
          .languageSources!
          .single;
      expect(german.languageCode, 'ger');
      expect(german.source, isNull);
      expect(german.type, SourceLanguageType.full);
      expect(german.toString(), '(ger)');

      final wasei = (await entry(2451740))
          .senseElements
          .single
          .languageSources!
          .single;
      expect(wasei.isWasei, isTrue);
      expect(wasei.source, 'poem-er');

      expect(
        (await entry(Sample.eat)).senseElements.first.languageSources,
        isNull,
      );
    });

    test('the senses of every glossary language are kept', () async {
      final eat = await entry(Sample.eat);
      expect(
        {
          for (final sense in eat.senseElements)
            for (final glossary in sense.glossaries) glossary.language,
        },
        {
          SenseLanguage.eng,
          SenseLanguage.dut,
          SenseLanguage.fre,
          SenseLanguage.ger,
          SenseLanguage.hun,
          SenseLanguage.rus,
          SenseLanguage.slv,
          SenseLanguage.spa,
          SenseLanguage.swe,
        },
      );
    });

    test('getEntry can restrict the senses to some languages', () async {
      final eat = (await dictionary.getEntry(
        Sample.eat,
        languages: {SenseLanguage.eng},
      ))!;
      expect(
        [
          for (final sense in eat.senseElements)
            [for (final glossary in sense.glossaries) glossary.text],
        ],
        [
          ['to eat'],
          ['to live on (e.g. a salary)', 'to live off', 'to subsist on'],
        ],
      );
    });

    test('collections cannot be modified', () async {
      final eat = await entry(Sample.eat);
      expect(() => eat.senseElements.clear(), throwsUnsupportedError);
      expect(() => eat.readingElements.clear(), throwsUnsupportedError);
      expect(() => eat.kanjiElements!.clear(), throwsUnsupportedError);
      expect(
        () => eat.senseElements.first.glossaries.clear(),
        throwsUnsupportedError,
      );
    });
  });

  group('clear', () {
    test('removes the dictionary and keeps the database open', () async {
      await dictionary.initFromFile(xmlFile: sampleFile, directory: directory);
      await dictionary.clear();
      expect(dictionary.isInitialized, isTrue);
      expect(dictionary.isEmpty, isTrue);
      expect(dictionary.info, isNull);
      expect(await find('kensaku'), isEmpty);
      expect(await dictionary.getEntry(Sample.eat), isNull);

      await dictionary.initFromFile(xmlFile: sampleFile);
      expect(dictionary.entryCount, sampleIds.length);
    });
  });
}
