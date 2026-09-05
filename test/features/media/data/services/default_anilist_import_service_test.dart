import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:flurre/data/database/app_database.dart';
import 'package:flurre/data/database/daos/library_dao.dart';
import 'package:flurre/data/database/daos/media_dao.dart';
import 'package:flurre/data/database/daos/watch_progress_dao.dart';
import 'package:flurre/features/media/data/providers/anilist/anilist_account_provider.dart';
import 'package:flurre/features/media/data/services/default_anilist_import_service.dart';
import 'package:flurre/features/media/domain/models/media_list_entry.dart';
import 'package:flurre/features/media/domain/watch_progress.dart';

class FakeAnilistAccountProvider implements AnilistAccountProvider {
  FakeAnilistAccountProvider(this.mockWatchlist);

  final List<MediaListEntry> mockWatchlist;

  @override
  Future<List<MediaListEntry>> readWatchlist() async {
    return mockWatchlist;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase db;
  late MediaDao mediaDao;
  late LibraryDao libraryDao;
  late WatchProgressDao watchProgressDao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    mediaDao = MediaDao(db);
    libraryDao = LibraryDao(db);
    watchProgressDao = WatchProgressDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('DefaultAnilistImportService', () {
    test('Empty list import', () async {
      final service = DefaultAnilistImportService(
        provider: FakeAnilistAccountProvider([]),
        mediaDao: mediaDao,
        libraryDao: libraryDao,
        watchProgressDao: watchProgressDao,
      );

      final data = await service.fetchData();
      final result = await service.importData(data);

      expect(result.importedWatchlistItems, 0);
      expect(result.importedEpisodes, 0);
      expect(result.errors, isEmpty);
    });

    test('First import inserts media, library item, and progress', () async {
      final entries = [
        MediaListEntry(
          providerId: 'anilist',
          providerMediaId: '12345',
          status: MediaListStatus.watching,
          title: 'Naruto',
          episodesWatched: 5,
          startedAt: DateTime.utc(2023, 1, 1),
        ),
      ];

      final service = DefaultAnilistImportService(
        provider: FakeAnilistAccountProvider(entries),
        mediaDao: mediaDao,
        libraryDao: libraryDao,
        watchProgressDao: watchProgressDao,
      );

      final data = await service.fetchData();
      final result = await service.importData(data);

      expect(result.importedWatchlistItems, 1);
      expect(result.importedEpisodes, 5);
      expect(result.errors, isEmpty);

      final libraryItems = await libraryDao.getWatchlist();
      expect(libraryItems.length, 1);
      expect(libraryItems.first.mediaId, 'anilist:12345');
      expect(libraryItems.first.isInWatchlist, isTrue);

      final media = await mediaDao.getMediaById('anilist:12345');
      expect(media, isNotNull);
      expect(media!.title, 'Naruto');

      final progress = await db.select(db.watchProgressTable).get();
      expect(progress.length, 1);
      expect(progress.first.mediaId, 'anilist:12345');
      expect(progress.first.episodeId, 'anilist:12345_ep_5');
      expect(
        progress.first.completionState,
        WatchCompletionState.completed.name,
      );
    });

    test('Maps statuses to isInWatchlist correctly', () async {
      final entries = [
        const MediaListEntry(
          providerId: 'anilist',
          providerMediaId: '1',
          status: MediaListStatus.watching,
        ),
        const MediaListEntry(
          providerId: 'anilist',
          providerMediaId: '2',
          status: MediaListStatus.completed,
        ),
        const MediaListEntry(
          providerId: 'anilist',
          providerMediaId: '3',
          status: MediaListStatus.planning,
        ),
        const MediaListEntry(
          providerId: 'anilist',
          providerMediaId: '4',
          status: MediaListStatus.dropped,
        ),
      ];

      final service = DefaultAnilistImportService(
        provider: FakeAnilistAccountProvider(entries),
        mediaDao: mediaDao,
        libraryDao: libraryDao,
        watchProgressDao: watchProgressDao,
      );

      final result = await service.importData(entries);
      expect(result.importedWatchlistItems, 4);

      final items = await libraryDao.getAllLibraryItems();
      expect(items.length, 4);

      final w1 = items.firstWhere((i) => i.mediaId == 'anilist:1');
      final w2 = items.firstWhere((i) => i.mediaId == 'anilist:2');
      final w3 = items.firstWhere((i) => i.mediaId == 'anilist:3');
      final w4 = items.firstWhere((i) => i.mediaId == 'anilist:4');

      expect(w1.isInWatchlist, isTrue); // watching
      expect(w2.isInWatchlist, isFalse); // completed
      expect(w3.isInWatchlist, isTrue); // planning
      expect(w4.isInWatchlist, isFalse); // dropped
    });

    test('Canonical reconciliation with existing MAL match', () async {
      // Pretend MAL media exists and has a provider mapping
      await mediaDao.upsertMedia(
        MediaCacheTableCompanion.insert(
          id: 'mal:987',
          title: 'Naruto (MAL)',
          cachedAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      await mediaDao.upsertProviderId(
        ProviderIdsTableCompanion.insert(
          entityType: 'media',
          entityId: 'mal:987',
          provider: 'anilist',
          providerSpecificId: '12345',
        ),
      );

      final entries = [
        const MediaListEntry(
          providerId: 'anilist',
          providerMediaId: '12345',
          status: MediaListStatus.watching,
          title: 'Naruto (Anilist)',
        ),
      ];

      final service = DefaultAnilistImportService(
        provider: FakeAnilistAccountProvider(entries),
        mediaDao: mediaDao,
        libraryDao: libraryDao,
        watchProgressDao: watchProgressDao,
      );

      final result = await service.importData(entries);
      expect(result.importedWatchlistItems, 1);

      final items = await libraryDao.getAllLibraryItems();
      expect(items.length, 1);
      // It should have mapped it to the existing mal:987 canonical ID
      expect(items.first.mediaId, 'mal:987');

      // Ensure we didn't create a new media cache entry for anilist:12345
      final newMedia = await mediaDao.getMediaById('anilist:12345');
      expect(newMedia, isNull);
    });

    test('Repeated import is idempotent (updates existing items)', () async {
      final entries1 = [
        MediaListEntry(
          providerId: 'anilist',
          providerMediaId: '123',
          status: MediaListStatus.watching,
          episodesWatched: 5,
        ),
      ];
      final entries2 = [
        MediaListEntry(
          providerId: 'anilist',
          providerMediaId: '123',
          status: MediaListStatus.completed,
          episodesWatched: 12,
        ),
      ];

      final service = DefaultAnilistImportService(
        provider: FakeAnilistAccountProvider([]),
        mediaDao: mediaDao,
        libraryDao: libraryDao,
        watchProgressDao: watchProgressDao,
      );

      await service.importData(entries1, overwrite: true);
      final items1 = await libraryDao.getAllLibraryItems();
      expect(items1.length, 1);
      expect(items1.first.isInWatchlist, isTrue);

      // Second import
      await service.importData(entries2, overwrite: true);
      final items2 = await libraryDao.getAllLibraryItems();
      expect(items2.length, 1); // still 1
      expect(items2.first.isInWatchlist, isFalse); // updated to completed

      final progress = await db.select(db.watchProgressTable).get();
      expect(progress.length, 2); // 5 and 12
    });
  });
}
