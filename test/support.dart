import 'dart:io';

import 'package:jm_dict/jm_dict.dart';
import 'package:sqlite3/sqlite3.dart';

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

/// Returns the coded values stored in the database at [path] that the enums
/// of the package cannot name, by kind.
///
/// A kind is missing from the result when all of its values are known. A
/// value starting with `&` is an XML entity the import failed to decode.
Map<String, List<String>> unknownCodes(String path) {
  final database = sqlite3.open(path, mode: OpenMode.readOnly);
  try {
    Set<String> column(String sql) => {
      for (final row in database.select(sql)) row['v'] as String,
    };
    Set<String> list(String table, String column_) => column(
      'SELECT DISTINCT j.value AS v FROM $table t, json_each(t.$column_) j',
    );

    // The `nfxx` codes all stand for [ReadingPriority.nf].
    final ranking = RegExp(r'^nf\d{2}$');
    final priorities = ReadingPriority.values.asNameMap();
    Object? priority(String code) =>
        ranking.hasMatch(code) ? ReadingPriority.nf : priorities[code];

    final kinds = <String, (Set<String>, Object? Function(String))>{
      'pos': (list('senses', 'parts_of_speech'), PartOfSpeech.fromCode),
      'field': (list('senses', 'fields'), SenseField.fromCode),
      'misc': (list('senses', 'miscellaneous'), SenseMiscellaneous.fromCode),
      'dial': (list('senses', 'dialects'), Dialect.fromCode),
      'ke_inf': (list('kanji_elements', 'information'), KanjiInfo.fromCode),
      're_inf': (list('reading_elements', 'information'), ReadingInfo.fromCode),
      'ke_pri': (list('kanji_elements', 'priorities'), priority),
      're_pri': (list('reading_elements', 'priorities'), priority),
      'g_type': (
        column('SELECT DISTINCT type AS v FROM glosses WHERE type IS NOT NULL'),
        GlossaryType.fromCode,
      ),
      'gloss language': (
        column('SELECT DISTINCT language AS v FROM glosses'),
        SenseLanguage.fromCode,
      ),
      'lsource language': (
        column(
          "SELECT DISTINCT json_extract(j.value, '\$.l') AS v "
          'FROM senses t, json_each(t.language_sources) j',
        ),
        SenseLanguage.fromCode,
      ),
    };
    return {
      for (final MapEntry(key: kind, value: (codes, fromCode)) in kinds.entries)
        if (codes.where((code) => fromCode(code) == null).toList()
            case final unknown when unknown.isNotEmpty)
          kind: unknown..sort(),
    };
  } finally {
    database.close();
  }
}
