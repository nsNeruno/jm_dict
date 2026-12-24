import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

import 'tables.dart';

part 'database.g.dart';

/// The file name of the dictionary database inside its directory.
const String databaseFileName = 'jm_dict.sqlite';

/// The keys of the [Metadata] table.
abstract final class MetadataKeys {
  /// Number of rows in [Entries].
  static const String entryCount = 'entry_count';

  /// The date of the "JMdict created" comment of the file, as `yyyy-MM-dd`.
  static const String dictionaryDate = 'dictionary_date';

  /// When the import finished, as an ISO 8601 UTC timestamp.
  static const String importedAt = 'imported_at';

  /// The glossary languages that were kept, as comma-separated codes, or `*`
  /// when all of them were.
  static const String languages = 'languages';

  /// `1` when only common entries were kept, otherwise `0`.
  static const String commonOnly = 'common_only';
}

/// The SQLite database the dictionary is stored in.
///
/// Every table except [Entries] is clustered by entry id (composite primary
/// key, `WITHOUT ROWID`), so the rows of an entry sit next to each other and
/// no secondary index is needed to load them.
@DriftDatabase(
  tables: [Entries, KanjiElements, ReadingElements, Senses, Glosses, Metadata],
)
class JMDictDatabase extends _$JMDictDatabase {
  /// Wraps an [executor] opened with [openInBackground] or [openDirect].
  JMDictDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // The content can always be imported again, so a schema change simply
      // starts over with empty tables.
      for (final table in allTables) {
        await migrator.deleteTable(table.actualTableName);
      }
      await migrator.createAll();
    },
  );

  /// The tables that hold dictionary content, parents first.
  List<TableInfo<Table, Object?>> get contentTables => [
    entries,
    kanjiElements,
    readingElements,
    senses,
    glosses,
    metadata,
  ];
}

/// Applied to every connection.
///
/// Write-ahead logging lets searches go on while another connection imports
/// a new dictionary file.
void _setup(Database database) {
  database
    ..execute('PRAGMA journal_mode = WAL')
    ..execute('PRAGMA synchronous = NORMAL')
    ..execute('PRAGMA busy_timeout = 10000');
}

/// Opens [file] on a background isolate owned by drift.
///
/// This is the connection searches run on.
QueryExecutor openInBackground(File file) =>
    NativeDatabase.createInBackground(file, setup: _setup);

/// Opens [file] on the current isolate.
///
/// This is the connection the import isolate writes through.
QueryExecutor openDirect(File file) => NativeDatabase(file, setup: _setup);
