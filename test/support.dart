import 'dart:io';

import 'package:jm_dict/jm_dict.dart';

/// The JMdict sample the tests import: 24 unmodified entries of the file
/// created on 2021-09-17.
final File sampleFile = File('test/fixtures/JMdict_sample.xml');

/// The sequence numbers of the entries of [sampleFile], in file order.
const List<int> sampleIds = [
  1000160, 1002430, 1013230, 1021980, 1053260, 1257410, 1257900, 1258330, //
  1358280, 1358340, 1567040, 2007560, 2100220, 2209940, 2314760, 2395610,
  2395720, 2445420, 2451740, 2581090, 2675170, 2777070, 2836549, 2839270,
];

/// The entries of [sampleFile] that are common, i.e. marked "(P)".
const Set<int> commonSampleIds = {
  1000160, 1002430, 1013230, 1257900, 1258330, 1358280, 1358340, 1567040, //
  2209940,
};

/// The entries of [sampleFile] that have German glossaries.
const Set<int> germanSampleIds = {
  1000160, 1002430, 1013230, 1053260, 1257410, 1257900, 1258330, 1358280, //
  1358340, 1567040, 2007560, 2209940,
};

/// Well-known entries of [sampleFile].
abstract final class Sample {
  /// Ｔシャツ [ティーシャツ]
  static const int tShirt = 1000160;

  /// お茶 [おちゃ]
  static const int tea = 1002430;

  /// 建策 [けんさく], not common
  static const int planning = 1257410;

  /// 検索 [けんさく], common
  static const int search = 1257900;

  /// 犬 [いぬ]
  static const int dog = 1258330;

  /// 食べる [たべる]
  static const int eat = 1358280;

  /// 食べ物 [たべもの]
  static const int food = 1358340;

  /// 戌 [いぬ], the zodiac sign
  static const int zodiacDog = 1567040;

  /// おもろい, Kansai dialect
  static const int omoroi = 2007560;

  /// 検索条件 [けんさくじょうけん], a computing term
  static const int searchCriteria = 2209940;

  /// こぶし大 [こぶしだい, けんだい]
  static const int fistSized = 2836549;
}

/// Creates an empty directory for one test.
Directory createTempDirectory() =>
    Directory.systemTemp.createTempSync('jm_dict_test_');

/// Deletes a directory made by [createTempDirectory].
void deleteTempDirectory(Directory directory) {
  if (directory.existsSync()) directory.deleteSync(recursive: true);
}

/// The sequence numbers of [entries], in order.
List<int> idsOf(Iterable<JMDictEntry> entries) => [
  for (final entry in entries) entry.entrySequence,
];
