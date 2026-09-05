import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/utils/constants.dart';
import 'daos/library_dao.dart';
import 'daos/media_dao.dart';
import 'daos/metadata_cache_dao.dart';
import 'daos/provider_preference_dao.dart';
import 'daos/season_dao.dart';
import 'daos/watch_progress_dao.dart';
import 'daos/playlist_dao.dart';
import 'tables/artworks_table.dart';
import 'tables/episodes_table.dart';
import 'tables/library_items_table.dart';
import 'tables/media_cache_table.dart';
import 'tables/metadata_cache_entries_table.dart';
import 'tables/provider_ids_table.dart';
import 'tables/provider_preferences_table.dart';
import 'tables/seasons_table.dart';
import 'tables/watch_progress_table.dart';
import 'tables/playlists_table.dart';
import 'tables/playlist_items_table.dart';

part 'app_database.g.dart';

/// The Flurre local Drift database.
///
/// All domain data is persisted through this database. The domain layer
/// has no Drift dependency; mappers in [lib/data/database/mappers/]
/// handle conversion at the boundary.
///
/// Production use: [AppDatabase.instance] (singleton).
/// Test use: [AppDatabase.forTesting] with an in-memory executor.
@DriftDatabase(
  tables: [
    MediaCacheTable,
    ProviderIdsTable,
    ArtworksTable,
    SeasonsTable,
    EpisodesTable,
    WatchProgressTable,
    LibraryItemsTable,
    ProviderPreferencesTable,
    MetadataCacheEntriesTable,
    PlaylistsTable,
    PlaylistItemsTable,
  ],
  daos: [
    MediaDao,
    SeasonDao,
    WatchProgressDao,
    LibraryDao,
    ProviderPreferenceDao,
    MetadataCacheDao,
    PlaylistDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Private constructor for production use (on-disk database).
  AppDatabase._() : super(_openConnection());

  /// Constructor for testing with a caller-supplied [QueryExecutor].
  ///
  /// Use [NativeDatabase.memory()] from `package:drift/native.dart`
  /// to get an isolated in-memory database per test.
  AppDatabase.forTesting(super.e);

  /// Production singleton. Do not use in tests.
  static final AppDatabase instance = AppDatabase._();

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(watchProgressTable, watchProgressTable.episodeNumber);
        await m.addColumn(watchProgressTable, watchProgressTable.episodeTitle);
        await m.addColumn(watchProgressTable, watchProgressTable.thumbnailUrl);
      }
    },
    beforeOpen: (details) async {
      // Enable SQLite foreign-key enforcement for every connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: AppConstants.databaseName);
  }
}


