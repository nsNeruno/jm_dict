# jm_dict

[![Pub](https://img.shields.io/pub/v/jm_dict.svg)](https://pub.dev/packages/jm_dict)

Implementation of the [JMdict Japanese Dictionary Project](https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project) as a Flutter plugin.

**Usage of this plugin must conform to the [Attribution and Credits](#attribution-and-credits) section below.**

- Imports `JMdict.gz` from an asset, a file or the network into a local SQLite database, on a background isolate and with progress reporting.
- Looks entries up by kana, romaji, kanji and meaning, including keywords that mix scripts such as `tabe物`.
- Filters by part of speech, field, usage, dialect, glossary language and commonness.
- Sorts by relevance, frequency of use, reading or entry number, and pages through results.
- Keeps only the glossary languages or the common words you need, to save space.

Upgrading from 0.x? See [Migrating from 0.x](#migrating-from-0x).

## Getting Started

```bash
flutter pub add jm_dict
```

The plugin needs Flutter 3.47 / Dart 3.13 or later and runs wherever `dart:io` is available, which excludes the web. The dictionary is stored with [Drift](https://pub.dev/packages/drift) in a SQLite database; SQLite itself comes bundled through the build hook of [sqlite3](https://pub.dev/packages/sqlite3), so there is nothing to set up.

`JMDict()` always returns the same instance. It has to be initialized once per app start, from the file [JMdict.gz](https://www.edrdg.org/pub/Nihongo/JMdict.gz), which contains the **JMdict XML** file. There are **three ways** to provide it. Each of them imports the file the first time it is called and only opens the existing database afterwards, unless `forceUpdate: true` asks for a new import.

### Provide from Asset
Place the **JMdict.gz** file within your project, typically inside a folder on the same level as the lib folder, then include it in the project's **_pubspec.yaml_**.

```yaml
# For example, the file is placed inside the assets folder,
# which is located on the same level as the lib folder
flutter:
  assets:
    - assets/JMdict.gz
```

Then call the **_initFromAsset_** method.
```dart
import 'package:jm_dict/jm_dict.dart';

await JMDict().initFromAsset(assetPath: 'assets/JMdict.gz');
```
Why the gz file? The XML file itself has a size of ±110 MB, which is too large to be included as an asset. The gz file has ±22 MB.

### Provide from File
If the app obtained the dictionary by itself, call the **_initFromFile_** method. Both the XML file and the gz file are accepted.
```dart
import 'dart:io';

import 'package:jm_dict/jm_dict.dart';

await JMDict().initFromFile(xmlFile: File('/path/to/JMdict.gz'));
```

### Provide Online
The plugin can download the file, from a default URL or from one you provide. The file is imported while it is downloaded, nothing but the database is stored.
```dart
import 'package:jm_dict/jm_dict.dart';

await JMDict().initFromNetwork();

/// with an alternative download URL and a timeout
await JMDict().initFromNetwork(
  archiveUri: Uri.parse('https://mystorage.somewhere.com/download/JMdict.gz'),
  timeout: const Duration(seconds: 30),
);
```
**Note**: this downloads a file of ±22 MB, which might take minutes on a slow connection. The app needs network access: the `android.permission.INTERNET` permission on Android and the `com.apple.security.network.client` entitlement on macOS.

### Reopening without importing
To find out whether a dictionary is already there before deciding where to get one from, open the database only:
```dart
final dict = JMDict();
await dict.open();
if (dict.isEmpty) {
  // Show a setup screen, then call one of the init methods.
}
```

### Showing progress
The import takes from a few seconds to a few minutes depending on the device. It runs on a background isolate, so the UI stays responsive, and every init method reports how far it is.
```dart
await JMDict().initFromAsset(
  assetPath: 'assets/JMdict.gz',
  onProgress: (progress) {
    // progress.stage: preparing, importing, finalizing, done
    // progress.fraction: 0.0 to 1.0, null if a download has no known size
    // progress.entriesProcessed: entries written so far
    print('${progress.stage.name} ${progress.fraction}');
  },
);
```
An import is all or nothing. If it fails with a `JMDictException`, for example because the connection dropped, the database still holds what it held before.

### Importing only what you need
The multilingual JMdict.gz has glossaries in nine languages. Pass **_JMDictImportOptions_** to keep only some of them, or only the common words.
```dart
await JMDict().initFromAsset(
  assetPath: 'assets/JMdict.gz',
  options: const JMDictImportOptions(
    languages: {SenseLanguage.eng},
    commonOnly: false,
  ),
);
```

| Options | Entries | Database size |
|---|---:|---:|
| everything (default) | 192,856 | 96 MB |
| `languages: {eng, ger}` | 192,856 | 63 MB |
| `languages: {eng}` | 192,856 | 48 MB |
| `commonOnly: true` | 22,440 | 27 MB |
| `languages: {eng}, commonOnly: true` | 22,440 | 7 MB |

Measured with the JMdict file created on 2021-09-17. Fewer languages also make searching by meaning faster. JMdict states the part of speech, field, usage and dialect on the English senses only, so keep `SenseLanguage.eng` if you show them or filter by them.

## Searching Entries
### Basic Search Usage
Look for results by providing a single keyword. `search` returns a `Future<List<JMDictEntry>>`.
```dart
import 'package:jm_dict/jm_dict.dart';

final dict = JMDict();

/// Returns entries whose romaji reading contains "kensaku", or whose
/// glossary/meaning contains the word "kensaku"
await dict.search(keyword: 'kensaku');

/// Returns entries whose reading contains けんさく. Hiragana and katakana are
/// interchangeable, so ケンサク finds the same entries
await dict.search(keyword: 'けんさく');

/// Returns entries whose written form contains this kanji keyword
await dict.search(keyword: '検索');

/// Glossaries of every imported language are searched
await dict.search(keyword: 'dog');
await dict.search(keyword: 'Hund');
```

### Mixed Keywords
A keyword may combine scripts: the part of a word you know in kanji, the rest in kana or romaji. The kanji have to appear in the written form and the kana or romaji in the reading, in the same order.
```dart
/// All of these find 食べ物 (たべもの)
await dict.search(keyword: 'tabe物');
await dict.search(keyword: 'たべ物');
await dict.search(keyword: '食べmono');

/// Romaji next to kana is read as kana: けんさく
await dict.search(keyword: 'kenさく');
```

### Match Mode
By default a text only has to contain the keyword. **_matchMode_** makes the search stricter.
```dart
/// 犬 (いぬ) and 戌 (いぬ), but not 子犬 (こいぬ)
await dict.search(keyword: 'inu', matchMode: JMDictMatchMode.exact);

/// Everything that begins with いぬ
await dict.search(keyword: 'いぬ', matchMode: JMDictMatchMode.startsWith);
```

### Filtering
A **_JMDictFilter_** narrows the results down by the traits of an entry. Every criterion that is given has to be met; within one criterion any of its values is enough.
```dart
/// Common godan verbs containing "mi"
await dict.search(
  keyword: 'mi',
  filter: const JMDictFilter(
    partOfSpeeches: {PartOfSpeech.v5r, PartOfSpeech.v5m},
    commonOnly: true,
  ),
);

/// With an empty keyword, the filter lists every entry it matches:
/// all i-adjectives of the Kansai dialect
await dict.search(
  keyword: '',
  filter: const JMDictFilter(
    partOfSpeeches: {PartOfSpeech.adj_i},
    dialects: {Dialect.ksb},
  ),
);

/// Search English glossaries only, and get entries with English senses only
await dict.search(
  keyword: 'dog',
  filter: const JMDictFilter(languages: {SenseLanguage.eng}),
);
```
The criteria are `partOfSpeeches`, `fields`, `miscellaneous`, `dialects`, `languages` and `commonOnly`. All tag enums carry the `code` used by JMdict and its English `description`, e.g. `PartOfSpeech.v5k.description` is "Godan verb with 'ku' ending".

### Sorting
```dart
await dict.search(keyword: 'kensaku', sort: JMDictSort.frequency);
await dict.search(
  keyword: 'kensaku',
  sort: JMDictSort.reading,
  descending: true,
);
```

| `JMDictSort` | Order |
|---|---|
| `relevance` (default) | Exact matches, then texts beginning with the keyword, then the rest; primary meanings and frequently used words first |
| `frequency` | Frequently used words first |
| `reading` | Gojūon order of the first reading |
| `entrySequence` | Order of the JMdict file |

### Limiting Results/Pagination
You can limit the number of results, and skip a number of them. A limit is strongly recommended: a short keyword can match tens of thousands of entries.
```dart
/// Limit search results to 10
await dict.search(keyword: 'sakai', limit: 10);

/// Skip the first 10 results
await dict.search(keyword: 'sakai', offset: 10);

/// Limit search results to 10, skip the first 20 results
await dict.search(keyword: 'saka', limit: 10, offset: 20);

/// The number of results without a limit, e.g. to show "1,234 entries"
final total = await dict.count(keyword: 'saka');
```

### Reading an Entry
```dart
final entry = (await dict.search(keyword: '検索', limit: 1)).first;

entry.entrySequence;                    // 1257900
entry.isCommon;                         // true
entry.kanjiElements?.first.element;     // 検索
entry.readingElements.first.element;    // けんさく
entry.readingElements.first.romaji;     // kensaku

for (final sense in entry.senseElements) {
  sense.partOfSpeeches;                 // {PartOfSpeech.n, PartOfSpeech.vs}
  sense.glossaries.map((g) => g.text);  // looking up (e.g. a word in a dictionary), ...
}

/// A single entry by its sequence number
await dict.getEntry(1257900);
```

## Maintaining the Dictionary
```dart
final dict = JMDict();

/// What the database holds
dict.info?.entryCount;       // 192856
dict.info?.dictionaryDate;   // the day the JMdict file was generated
dict.info?.languages;        // null if all languages were imported

/// Replace the content with the current JMdict.gz, keeping the import
/// options. Searches keep working on the old content meanwhile
await dict.update();

/// Remove the content and free the space
await dict.clear();

/// Close the database
await dict.close();
```

## Migrating from 0.x
Version 1.0.0 replaces ObjectBox with Drift. The dictionary has to be imported again, and some calls changed:

- `search` returns a `Future` and throws a `StateError` instead of returning `null` when the plugin is not initialized.
- `update` returns `Future<void>` and throws a `JMDictException` instead of returning `false`.
- `timeout` is a `Duration` instead of a number of seconds.
- `forceUpdate` replaces the content instead of merging into it.
- `close` and `removeCachedFiles` return a `Future`.
- `Dialect.hcb` and `Dialect.obs` are now `Dialect.hob` and `Dialect.osb`, the codes JMdict actually uses.
- `SenseLanguageSource.source` is nullable, and `ReadingElement.toRomaji` is deprecated in favour of `romaji`.
- `JMDictEntry` and its elements are plain immutable classes.

The old data is not removed automatically. To free the space once after upgrading:
```dart
/// Deletes the ObjectBox store of 0.x. Only call this if your app does not
/// use ObjectBox itself, since all stores share that folder by default.
await JMDict().deleteLegacyStore();

/// Deletes the temporary JMdict files 0.x left behind.
await JMDict().removeCachedFiles();
```

## Limitations
- Keywords are compared as plain text: there is no stemming, de-inflection or typo tolerance. Glossaries are compared case-insensitively for ASCII letters only.
- Romaji is Hepburn with long vowels spelled out, as they are written in kana: とうきょう is `toukyou` and ラーメン is `raamen`.
- Mixed keywords are matched by position, not by which kana belong to which kanji, so a short kana part may match more entries than intended.
- A tag that is newer than this version of the plugin is dropped from the typed sets of an entry until the plugin learns it.
- Entries cannot be edited, and only JMdict is covered, not JMnedict or KANJIDIC.
- The web is not supported.

## Attribution and Credits

[![CC BY-SA 3.0][cc-by-sa-image]][cc-by-sa]

[cc-by-sa]: http://creativecommons.org/licenses/by-sa/3.0/
[cc-by-sa-image]: https://licensebuttons.net/l/by-sa/3.0/88x31.png
This package uses the [JMdict/EDICT](https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project) dictionary file. This file is the property of  the [Electronic Dictionary Research and Development Group](https://www.edrdg.org/), and is used in conformance with the Group's [licence](https://www.edrdg.org/edrdg/licence.html) which are made available under [Creative Commons Attribution-ShareAlike 3.0 Unported][cc-by-sa].
