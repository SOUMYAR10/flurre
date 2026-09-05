import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/daos/library_dao.dart';
import '../database/daos/media_dao.dart';
import '../database/daos/metadata_cache_dao.dart';
import '../database/daos/provider_preference_dao.dart';
import '../database/daos/season_dao.dart';
import '../database/daos/watch_progress_dao.dart';
import '../database/daos/playlist_dao.dart';

/// Provides the application [AppDatabase] singleton.
///
/// In tests, override this provider to inject an in-memory database:
///
/// ```dart
/// final container = ProviderContainer(
///   overrides: [
///     appDatabaseProvider.overrideWithValue(
///       AppDatabase.forTesting(NativeDatabase.memory()),
///     ),
///   ],
/// );
/// ```
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => AppDatabase.instance,
  name: 'appDatabaseProvider',
);

/// Provides [MediaDao]. Prefer this over depending on the database directly.
final mediaDaoProvider = Provider<MediaDao>(
  (ref) => ref.watch(appDatabaseProvider).mediaDao,
  name: 'mediaDaoProvider',
);

/// Provides [SeasonDao].
final seasonDaoProvider = Provider<SeasonDao>(
  (ref) => ref.watch(appDatabaseProvider).seasonDao,
  name: 'seasonDaoProvider',
);

/// Provides [WatchProgressDao].
final watchProgressDaoProvider = Provider<WatchProgressDao>(
  (ref) => ref.watch(appDatabaseProvider).watchProgressDao,
  name: 'watchProgressDaoProvider',
);

/// Provides [LibraryDao].
final libraryDaoProvider = Provider<LibraryDao>(
  (ref) => ref.watch(appDatabaseProvider).libraryDao,
  name: 'libraryDaoProvider',
);

/// Provides [ProviderPreferenceDao].
final providerPreferenceDaoProvider = Provider<ProviderPreferenceDao>(
  (ref) => ref.watch(appDatabaseProvider).providerPreferenceDao,
  name: 'providerPreferenceDaoProvider',
);

/// Provides [MetadataCacheDao].
final metadataCacheDaoProvider = Provider<MetadataCacheDao>(
  (ref) => ref.watch(appDatabaseProvider).metadataCacheDao,
  name: 'metadataCacheDaoProvider',
);

/// Provides [PlaylistDao].
final playlistDaoProvider = Provider<PlaylistDao>(
  (ref) => ref.watch(appDatabaseProvider).playlistDao,
  name: 'playlistDaoProvider',
);

