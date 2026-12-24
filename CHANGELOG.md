## 1.0.0

**Breaking**: the local database moved from ObjectBox to [Drift](https://pub.dev/packages/drift) (SQLite), so the dictionary has to be imported again after upgrading. See "Migrating from 0.x" in the README.

* Replaced ObjectBox with Drift `^2.36.0`. SQLite is bundled through the build hook of `sqlite3`, no native setup is needed
* Requires Flutter 3.47 / Dart 3.13, and updated every dependency. `archive`, `flat_buffers`, `platform` and the ObjectBox packages are no longer used
* The import runs on a background isolate, reads the file as a stream without unpacking it to a temporary file, and is all or nothing: a failed import keeps the previous content
* Added `onProgress` to `initFromAsset`, `initFromFile`, `initFromNetwork` and `update`
* Added `JMDictImportOptions` to import only some glossary languages and/or only common entries, which shrinks the database from 96 MB to as little as 7 MB
* `initFromFile` accepts the gz file as well as the XML file
* `initFromNetwork` and `update` download over HTTPS by default (`JMDict.defaultArchiveUri`) and import while downloading
* Added searching with mixed scripts, e.g. `tabe物`, `たべ物` or `食べmono` for 食べ物
* Hiragana and katakana, and full-width and half-width letters, are interchangeable in keywords
* Added `matchMode` (`contains`, `startsWith`, `exact`) to `search`
* Added `filter` to `search`: `JMDictFilter` narrows results down by part of speech, field, usage, dialect, glossary language and commonness, and lists entries without a keyword
* Added `sort` and `descending` to `search`: relevance (new default), frequency of use, reading or entry number
* Added `count`, `getEntry`, `open`, `clear`, `info`, `entryCount`, `isInitialized` and `isLoading`
* Added `deleteLegacyStore` to remove the ObjectBox store of 0.x, and fixed `removeCachedFiles`, which did not delete anything
* Added `code` and `description` to all tag enums (through the new `JMDictTag` interface), and the tags JMdict introduced since 2021
* Added `isCommon` to entries and elements, `ReadingElement.romaji`, and `languageCode` to glossaries and loanword sources
* `search` returns a `Future` and throws a `StateError` when the plugin is not initialized, instead of returning `null`
* `update` returns `Future<void>` and throws a `JMDictException` on failure, instead of returning `false`
* `timeout` is a `Duration` instead of a number of seconds
* `forceUpdate` replaces the content instead of merging into it
* Renamed `Dialect.hcb` and `Dialect.obs` to `Dialect.hob` and `Dialect.osb`. The old names did not match the codes of JMdict, so these dialects were never reported
* Fixed loanword sources: languages outside of the glossary languages were reported as English, and sources without a word were dropped. `SenseLanguageSource.source` is nullable now
* Fixed the documentation of the enum values, which was attached to the wrong value, and documented the whole public API
* Removed the console output during import and search
* Rebuilt the example app

## 0.2.0

* Dependency updates

## 0.1.0+3

* Added stronger affirmation of the licensing matters on README.md

## 0.1.0+2

* Updated wrong LICENSE from MIT to CC-BY-SA 3.0
* Updated missing attribution on README.md

## 0.1.0+1

* Replaced line break HTML tags with double space (README.md)

## 0.1.0

* Initial release with basic capabilities.
