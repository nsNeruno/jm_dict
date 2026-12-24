# jm_dict_example

A small Japanese dictionary app that shows how to use the
[jm_dict](https://pub.dev/packages/jm_dict) package.

```bash
flutter run
```

On the first run the app asks which glossary languages to keep and imports the
bundled `assets/raw/JMdict.gz`, or downloads the current file. Afterwards it
opens straight into the search.

| File | Shows |
|---|---|
| `lib/main.dart` | Opening the database with `JMDict().open()` and deciding between setup and search |
| `lib/src/import_panel.dart` | `initFromAsset`, `initFromNetwork`, `update`, `JMDictImportOptions`, progress reporting |
| `lib/src/search_model.dart` | `search` with `limit`/`offset` paging, `count` |
| `lib/src/search_page.dart` | Search-as-you-type, match modes, sort orders |
| `lib/src/filter_page.dart` | Building a `JMDictFilter`; one picker for every tag enum through `JMDictTag` |
| `lib/src/entry_tile.dart`, `lib/src/entry_page.dart` | Reading a `JMDictEntry`: written forms, readings, senses, cross-references |
| `lib/src/dictionary_page.dart` | `info`, replacing the dictionary, `clear` |

The bundled dictionary file is the property of the
[Electronic Dictionary Research and Development Group](https://www.edrdg.org/),
and is used in conformance with the Group's
[licence](https://www.edrdg.org/edrdg/licence.html).
