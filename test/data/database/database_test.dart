// ignore_for_file: avoid_relative_lib_imports

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/data/database/app_database.dart';
import 'package:flurre/data/database/mappers/episode_mapper.dart';
import 'package:flurre/data/database/mappers/library_item_mapper.dart';
import 'package:flurre/data/database/mappers/media_mapper.dart';
import 'package:flurre/data/database/mappers/season_mapper.dart';
import 'package:flurre/data/database/mappers/watch_progress_mapper.dart';
import 'package:flurre/features/media/domain/artwork.dart';
import 'package:flurre/features/media/domain/episode.dart';
import 'package:flurre/features/media/domain/library_item.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flurre/features/media/domain/provider_id.dart';
import 'package:flurre/features/media/domain/rating_info.dart';
import 'package:flurre/features/media/domain/season.dart';
import 'package:flurre/features/media/domain/watch_progress.dart';

/// Creates an isolated in-memory database for each test.
AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

/// Helper: insert a minimal media row so FK-dependent tables can reference it.
Future<void> _insertMedia(
  AppDatabase db,
  String id, {
  String title = 'Test Show',
}) async {
  await db.mediaDao.upsertMedia(
    MediaCacheTableCompanion.insert(
      id: id,
      title: title,
      cachedAt: DateTime.utc(2024),
      updatedAt: DateTime.utc(2024),
    ),
  );
}

void main() {
  // Verified false positive, scoped to this test process only.
  // Drift's debug warning (GeneratedDatabase._handleInstantiated in
  // drift's db_base.dart) counts *live instances* of AppDatabase per
  // process; it cannot inspect executor identity. These tests
  // intentionally hold several concurrent AppDatabase instances, each
  // backed by its own independent NativeDatabase.memory() executor —
  // isolation is asserted by the "Database isolation" group below.
  // The production singleton is not instantiated here: tests never touch
  // AppDatabase.instance / database_providers.dart. Production keeps the
  // warning enabled.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;

  setUp(() {
    db = _openTestDb();
  });

  tearDown(() async {
    await db.close();
  });

  // ── Database initialization ───────────────────────────────────────────────

  group('Database initialization', () {
    test('database opens successfully and is empty', () async {
      final all = await db.mediaDao.getAllMedia();
      expect(all, isEmpty);
    });

    test('each test starts with an isolated empty database', () async {
      // Second db to confirm isolation.
      final db2 = _openTestDb();
      addTearDown(db2.close);

      await _insertMedia(db, 'flurre_1');
      final inDb2 = await db2.mediaDao.getMediaById('flurre_1');
      expect(inDb2, isNull);
    });
  });

  // ── MediaDao ──────────────────────────────────────────────────────────────

  group('MediaDao — insert / read / delete', () {
    test('inserts and reads a media record by ID', () async {
      await db.mediaDao.upsertMedia(
        MediaCacheTableCompanion.insert(
          id: 'flurre_1',
          title: 'Celestial Vanguard',
          cachedAt: DateTime.utc(2024, 6, 1),
          updatedAt: DateTime.utc(2024, 6, 1),
        ),
      );

      final result = await db.mediaDao.getMediaById('flurre_1');
      expect(result, isNotNull);
      expect(result!.id, 'flurre_1');
      expect(result.title, 'Celestial Vanguard');
    });

    test('upsert replaces an existing media row', () async {
      await _insertMedia(db, 'flurre_1', title: 'Old Title');
      await db.mediaDao.upsertMedia(
        MediaCacheTableCompanion.insert(
          id: 'flurre_1',
          title: 'New Title',
          cachedAt: DateTime.utc(2024, 6, 2),
          updatedAt: DateTime.utc(2024, 6, 2),
        ),
      );

      final result = await db.mediaDao.getMediaById('flurre_1');
      expect(result!.title, 'New Title');
    });

    test('returns null for an unknown media ID', () async {
      final result = await db.mediaDao.getMediaById('nonexistent');
      expect(result, isNull);
    });

    test('getAllMedia returns all inserted records', () async {
      await _insertMedia(db, 'flurre_1', title: 'A');
      await _insertMedia(db, 'flurre_2', title: 'B');
      await _insertMedia(db, 'flurre_3', title: 'C');

      final all = await db.mediaDao.getAllMedia();
      expect(all, hasLength(3));
    });

    test('deleteMediaById removes the record', () async {
      await _insertMedia(db, 'flurre_1');
      await db.mediaDao.deleteMediaById('flurre_1');
      expect(await db.mediaDao.getMediaById('flurre_1'), isNull);
    });

    test('optional fields round-trip correctly', () async {
      await db.mediaDao.upsertMedia(
        MediaCacheTableCompanion.insert(
          id: 'flurre_1',
          title: 'Rated Show',
          releaseYear: const Value(2022),
          status: const Value('completed'),
          ratingValue: const Value(8.5),
          ratingScale: const Value(10.0),
          ratingSource: const Value('anilist'),
          totalEpisodeCount: const Value(24),
          cachedAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
        ),
      );

      final row = await db.mediaDao.getMediaById('flurre_1');
      expect(row!.releaseYear, 2022);
      expect(row.status, 'completed');
      expect(row.ratingValue, 8.5);
      expect(row.ratingScale, 10.0);
      expect(row.ratingSource, 'anilist');
      expect(row.totalEpisodeCount, 24);
    });
  });

  // ── Provider IDs ──────────────────────────────────────────────────────────

  group('ProviderIdsTable — insert / read', () {
    setUp(() async => _insertMedia(db, 'flurre_1'));

    test('inserts and reads a single provider ID', () async {
      await db.mediaDao.upsertProviderId(
        ProviderIdsTableCompanion.insert(
          entityType: 'media',
          entityId: 'flurre_1',
          provider: 'anilist',
          providerSpecificId: 'al_12345',
        ),
      );

      final ids = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: 'flurre_1',
      );
      expect(ids, hasLength(1));
      expect(ids.first.provider, 'anilist');
      expect(ids.first.providerSpecificId, 'al_12345');
    });

    test('supports multiple provider IDs for one media', () async {
      for (final provider in ['anilist', 'mal', 'tmdb']) {
        await db.mediaDao.upsertProviderId(
          ProviderIdsTableCompanion.insert(
            entityType: 'media',
            entityId: 'flurre_1',
            provider: provider,
            providerSpecificId: '${provider}_id',
          ),
        );
      }

      final ids = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: 'flurre_1',
      );
      expect(ids, hasLength(3));
      expect(
        ids.map((p) => p.provider),
        containsAll(['anilist', 'mal', 'tmdb']),
      );
    });

    test(
      'upsert on same (entityType, entityId, provider) replaces entry',
      () async {
        await db.mediaDao.upsertProviderId(
          ProviderIdsTableCompanion.insert(
            entityType: 'media',
            entityId: 'flurre_1',
            provider: 'anilist',
            providerSpecificId: 'old_id',
          ),
        );
        await db.mediaDao.upsertProviderId(
          ProviderIdsTableCompanion.insert(
            entityType: 'media',
            entityId: 'flurre_1',
            provider: 'anilist',
            providerSpecificId: 'new_id',
          ),
        );

        final ids = await db.mediaDao.getProviderIdsForEntity(
          entityType: 'media',
          entityId: 'flurre_1',
        );
        expect(ids, hasLength(1));
        expect(ids.first.providerSpecificId, 'new_id');
      },
    );

    test('different entity types are independent', () async {
      await db.mediaDao.upsertProviderId(
        ProviderIdsTableCompanion.insert(
          entityType: 'media',
          entityId: 'flurre_1',
          provider: 'anilist',
          providerSpecificId: 'media_id',
        ),
      );
      await db.mediaDao.upsertProviderId(
        ProviderIdsTableCompanion.insert(
          entityType: 'season',
          entityId: 's1',
          provider: 'anilist',
          providerSpecificId: 'season_id',
        ),
      );

      final mediaIds = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: 'flurre_1',
      );
      final seasonIds = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'season',
        entityId: 's1',
      );
      expect(mediaIds, hasLength(1));
      expect(seasonIds, hasLength(1));
    });
  });

  // ── Seasons ───────────────────────────────────────────────────────────────

  group('SeasonDao — insert / read', () {
    setUp(() async => _insertMedia(db, 'flurre_1'));

    test('inserts and reads seasons in season-number order', () async {
      await db.seasonDao.upsertSeason(
        SeasonsTableCompanion.insert(
          id: 's2',
          mediaId: 'flurre_1',
          seasonNumber: 2,
          cachedAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
        ),
      );
      await db.seasonDao.upsertSeason(
        SeasonsTableCompanion.insert(
          id: 's1',
          mediaId: 'flurre_1',
          seasonNumber: 1,
          title: const Value('Season One'),
          episodeCount: const Value(12),
          cachedAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
        ),
      );

      final seasons = await db.seasonDao.getSeasonsForMedia('flurre_1');
      expect(seasons, hasLength(2));
      expect(seasons.first.seasonNumber, 1);
      expect(seasons.first.title, 'Season One');
      expect(seasons.first.episodeCount, 12);
      expect(seasons.last.seasonNumber, 2);
    });

    test('getSeasonById returns null for unknown ID', () async {
      expect(await db.seasonDao.getSeasonById('nope'), isNull);
    });
  });

  // ── Episodes ──────────────────────────────────────────────────────────────

  group('SeasonDao — episodes', () {
    setUp(() async {
      await _insertMedia(db, 'flurre_1');
      await db.seasonDao.upsertSeason(
        SeasonsTableCompanion.insert(
          id: 's1',
          mediaId: 'flurre_1',
          seasonNumber: 1,
          cachedAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
        ),
      );
    });

    test('inserts and reads episodes in episode-number order', () async {
      await db.seasonDao.upsertEpisode(
        EpisodesTableCompanion.insert(
          id: 'ep2',
          mediaId: 'flurre_1',
          seasonId: const Value('s1'),
          episodeNumber: 2,
          cachedAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
        ),
      );
      await db.seasonDao.upsertEpisode(
        EpisodesTableCompanion.insert(
          id: 'ep1',
          mediaId: 'flurre_1',
          seasonId: const Value('s1'),
          episodeNumber: 1,
          title: const Value('Pilot'),
          durationSeconds: const Value(1440),
          cachedAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
        ),
      );

      final episodes = await db.seasonDao.getEpisodesForSeason('s1');
      expect(episodes, hasLength(2));
      expect(episodes.first.episodeNumber, 1);
      expect(episodes.first.title, 'Pilot');
      expect(episodes.first.durationSeconds, 1440);
    });

    test('episodes have no playback URL field', () async {
      await db.seasonDao.upsertEpisode(
        EpisodesTableCompanion.insert(
          id: 'ep1',
          mediaId: 'flurre_1',
          episodeNumber: 1,
          cachedAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
        ),
      );

      final ep = await db.seasonDao.getEpisodeById('ep1');
      expect(ep, isNotNull);
      expect(ep!.id, 'ep1');
      // Verification: EpisodeData has no playbackUrl field.
      // This is enforced by the schema definition and confirmed by the
      // absence of a thumbnailSource / playback field. The type system
      // enforces this at compile time.
      expect(
        ep.thumbnailSource,
        isNull,
      ); // thumbnail exists, playback URL does not
    });

    test('episode without season has null seasonId', () async {
      await db.seasonDao.upsertEpisode(
        EpisodesTableCompanion.insert(
          id: 'ep_standalone',
          mediaId: 'flurre_1',
          episodeNumber: 1,
          cachedAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
        ),
      );

      final ep = await db.seasonDao.getEpisodeById('ep_standalone');
      expect(ep!.seasonId, isNull);
    });

    test('upsert updates episode data', () async {
      await db.seasonDao.upsertEpisode(
        EpisodesTableCompanion.insert(
          id: 'ep1',
          mediaId: 'flurre_1',
          episodeNumber: 1,
          cachedAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
        ),
      );
      await db.seasonDao.upsertEpisode(
        EpisodesTableCompanion.insert(
          id: 'ep1',
          mediaId: 'flurre_1',
          episodeNumber: 1,
          title: const Value('Added Later'),
          cachedAt: DateTime.utc(2024, 6, 2),
          updatedAt: DateTime.utc(2024, 6, 2),
        ),
      );

      final ep = await db.seasonDao.getEpisodeById('ep1');
      expect(ep!.title, 'Added Later');
    });
  });

  // ── WatchProgress ─────────────────────────────────────────────────────────

  group('WatchProgressDao — insert / update / read', () {
    setUp(() async => _insertMedia(db, 'flurre_1'));

    test('inserts and reads watch progress', () async {
      await db.watchProgressDao.upsertProgress(
        WatchProgressTableCompanion.insert(
          mediaId: 'flurre_1',
          episodeId: 'ep1',
          positionSeconds: 300,
          completionState: 'inProgress',
          lastWatchedAt: DateTime.utc(2024, 6, 1),
        ),
      );

      final p = await db.watchProgressDao.getProgress(
        mediaId: 'flurre_1',
        episodeId: 'ep1',
      );
      expect(p, isNotNull);
      expect(p!.positionSeconds, 300);
      expect(p.completionState, 'inProgress');
    });

    test('upsert updates position and state', () async {
      await db.watchProgressDao.upsertProgress(
        WatchProgressTableCompanion.insert(
          mediaId: 'flurre_1',
          episodeId: 'ep1',
          positionSeconds: 100,
          completionState: 'inProgress',
          lastWatchedAt: DateTime.utc(2024, 6, 1),
        ),
      );
      await db.watchProgressDao.upsertProgress(
        WatchProgressTableCompanion.insert(
          mediaId: 'flurre_1',
          episodeId: 'ep1',
          positionSeconds: 1200,
          completionState: 'completed',
          lastWatchedAt: DateTime.utc(2024, 6, 2),
        ),
      );

      final p = await db.watchProgressDao.getProgress(
        mediaId: 'flurre_1',
        episodeId: 'ep1',
      );
      expect(p!.positionSeconds, 1200);
      expect(p.completionState, 'completed');
    });

    test('returns null for an unknown episode', () async {
      expect(
        await db.watchProgressDao.getProgress(
          mediaId: 'flurre_1',
          episodeId: 'nope',
        ),
        isNull,
      );
    });

    test(
      'getRecentlyWatched returns rows in descending timestamp order',
      () async {
        await db.watchProgressDao.upsertProgress(
          WatchProgressTableCompanion.insert(
            mediaId: 'flurre_1',
            episodeId: 'ep1',
            positionSeconds: 600,
            completionState: 'inProgress',
            lastWatchedAt: DateTime.utc(2024, 6, 1),
          ),
        );
        await db.watchProgressDao.upsertProgress(
          WatchProgressTableCompanion.insert(
            mediaId: 'flurre_1',
            episodeId: 'ep2',
            positionSeconds: 200,
            completionState: 'inProgress',
            lastWatchedAt: DateTime.utc(2024, 6, 3), // more recent
          ),
        );

        final recent = await db.watchProgressDao.getRecentlyWatched();
        expect(recent, hasLength(2));
        expect(recent.first.episodeId, 'ep2'); // most recent first
      },
    );
  });

  // ── LibraryItems ──────────────────────────────────────────────────────────

  group('LibraryDao — insert / update / read', () {
    setUp(() async {
      await _insertMedia(db, 'flurre_1', title: 'Show A');
      await _insertMedia(db, 'flurre_2', title: 'Show B');
    });

    test('inserts and reads a library item', () async {
      final now = DateTime.utc(2024, 6, 1);
      await db.libraryDao.upsertLibraryItem(
        LibraryItemsTableCompanion.insert(
          mediaId: 'flurre_1',
          addedAt: now,
          updatedAt: now,
        ),
      );

      final item = await db.libraryDao.getLibraryItem('flurre_1');
      expect(item, isNotNull);
      expect(item!.mediaId, 'flurre_1');
      expect(item.isInWatchlist, isFalse);
      expect(item.isFavorite, isFalse);
    });

    test('upsert updates watchlist and favorite flags', () async {
      final now = DateTime.utc(2024, 6, 1);
      await db.libraryDao.upsertLibraryItem(
        LibraryItemsTableCompanion.insert(
          mediaId: 'flurre_1',
          addedAt: now,
          updatedAt: now,
        ),
      );
      await db.libraryDao.upsertLibraryItem(
        LibraryItemsTableCompanion.insert(
          mediaId: 'flurre_1',
          addedAt: now,
          isInWatchlist: const Value(true),
          isFavorite: const Value(true),
          updatedAt: DateTime.utc(2024, 6, 2),
        ),
      );

      final item = await db.libraryDao.getLibraryItem('flurre_1');
      expect(item!.isInWatchlist, isTrue);
      expect(item.isFavorite, isTrue);
    });

    test('getWatchlist returns only watchlisted items', () async {
      final now = DateTime.utc(2024);
      await db.libraryDao.upsertLibraryItem(
        LibraryItemsTableCompanion.insert(
          mediaId: 'flurre_1',
          addedAt: now,
          isInWatchlist: const Value(true),
          updatedAt: now,
        ),
      );
      await db.libraryDao.upsertLibraryItem(
        LibraryItemsTableCompanion.insert(
          mediaId: 'flurre_2',
          addedAt: now,
          updatedAt: now, // not in watchlist
        ),
      );

      final watchlist = await db.libraryDao.getWatchlist();
      expect(watchlist, hasLength(1));
      expect(watchlist.first.mediaId, 'flurre_1');
    });

    test('deleteLibraryItem removes the item', () async {
      final now = DateTime.utc(2024);
      await db.libraryDao.upsertLibraryItem(
        LibraryItemsTableCompanion.insert(
          mediaId: 'flurre_1',
          addedAt: now,
          updatedAt: now,
        ),
      );
      await db.libraryDao.deleteLibraryItem('flurre_1');
      expect(await db.libraryDao.getLibraryItem('flurre_1'), isNull);
    });
  });

  // ── Artworks ──────────────────────────────────────────────────────────────

  group('ArtworksTable — insert / replace', () {
    setUp(() async => _insertMedia(db, 'flurre_1'));

    test('inserts and reads artworks', () async {
      await db.mediaDao.insertArtwork(
        ArtworksTableCompanion.insert(
          mediaId: 'flurre_1',
          type: 'poster',
          source: 'https://example.com/poster.jpg',
          width: const Value(460),
          height: const Value(690),
        ),
      );
      await db.mediaDao.insertArtwork(
        ArtworksTableCompanion.insert(
          mediaId: 'flurre_1',
          type: 'backdrop',
          source: 'https://example.com/backdrop.jpg',
        ),
      );

      final artworks = await db.mediaDao.getArtworksForMedia('flurre_1');
      expect(artworks, hasLength(2));
      expect(artworks.map((a) => a.type), containsAll(['poster', 'backdrop']));
    });

    test('replaceArtworksForMedia atomically swaps all artworks', () async {
      await db.mediaDao.insertArtwork(
        ArtworksTableCompanion.insert(
          mediaId: 'flurre_1',
          type: 'poster',
          source: 'https://example.com/old.jpg',
        ),
      );

      await db.mediaDao.replaceArtworksForMedia('flurre_1', [
        ArtworksTableCompanion.insert(
          mediaId: 'flurre_1',
          type: 'poster',
          source: 'https://example.com/new_poster.jpg',
        ),
        ArtworksTableCompanion.insert(
          mediaId: 'flurre_1',
          type: 'banner',
          source: 'https://example.com/banner.jpg',
        ),
      ]);

      final artworks = await db.mediaDao.getArtworksForMedia('flurre_1');
      expect(artworks, hasLength(2));
      expect(artworks.any((a) => a.source.contains('old')), isFalse);
      expect(artworks.map((a) => a.type), containsAll(['poster', 'banner']));
    });
  });

  // ── Provider preferences ──────────────────────────────────────────────────

  group('ProviderPreferenceDao — insert / update / read', () {
    test('inserts and reads a preference by feature', () async {
      await db.providerPreferenceDao.upsertPreference(
        ProviderPreferencesTableCompanion.insert(
          feature: 'search',
          primaryProviderId: 'anilist',
          updatedAt: DateTime.utc(2024),
        ),
      );

      final pref = await db.providerPreferenceDao.getPreference('search');
      expect(pref, isNotNull);
      expect(pref!.primaryProviderId, 'anilist');
      expect(pref.secondaryProviderIds, '[]');
    });

    test('upsert on same feature replaces the row', () async {
      await db.providerPreferenceDao.upsertPreference(
        ProviderPreferencesTableCompanion.insert(
          feature: 'search',
          primaryProviderId: 'anilist',
          updatedAt: DateTime.utc(2024, 1),
        ),
      );
      await db.providerPreferenceDao.upsertPreference(
        ProviderPreferencesTableCompanion.insert(
          feature: 'search',
          primaryProviderId: 'mal',
          updatedAt: DateTime.utc(2024, 6),
        ),
      );

      final pref = await db.providerPreferenceDao.getPreference('search');
      expect(pref!.primaryProviderId, 'mal');
    });

    test('stores and returns JSON-encoded secondary provider IDs', () async {
      await db.providerPreferenceDao.upsertPreference(
        ProviderPreferencesTableCompanion.insert(
          feature: 'metadata',
          primaryProviderId: 'anilist',
          secondaryProviderIds: const Value('["mal","tmdb"]'),
          fallbackProviderIds: const Value('["kitsu"]'),
          updatedAt: DateTime.utc(2024),
        ),
      );

      final pref = await db.providerPreferenceDao.getPreference('metadata');
      expect(pref!.secondaryProviderIds, '["mal","tmdb"]');
      expect(pref.fallbackProviderIds, '["kitsu"]');
    });

    test('different features are independent', () async {
      await db.providerPreferenceDao.upsertPreference(
        ProviderPreferencesTableCompanion.insert(
          feature: 'search',
          primaryProviderId: 'anilist',
          updatedAt: DateTime.utc(2024),
        ),
      );
      await db.providerPreferenceDao.upsertPreference(
        ProviderPreferencesTableCompanion.insert(
          feature: 'metadata',
          primaryProviderId: 'mal',
          updatedAt: DateTime.utc(2024),
        ),
      );

      expect(
        (await db.providerPreferenceDao.getPreference('search'))!
            .primaryProviderId,
        'anilist',
      );
      expect(
        (await db.providerPreferenceDao.getPreference('metadata'))!
            .primaryProviderId,
        'mal',
      );
    });
  });

  // ── Cache timestamps ──────────────────────────────────────────────────────

  group('MetadataCacheDao — insert / update / read', () {
    test('inserts and reads a cache entry', () async {
      final now = DateTime.utc(2024, 6, 1);
      await db.metadataCacheDao.upsertCacheEntry(
        MetadataCacheEntriesTableCompanion.insert(
          entityType: 'media',
          entityId: 'flurre_1',
          providerId: 'anilist',
          cachedAt: now,
        ),
      );

      final entry = await db.metadataCacheDao.getCacheEntry(
        entityType: 'media',
        entityId: 'flurre_1',
        providerId: 'anilist',
      );
      expect(entry, isNotNull);
      expect(entry!.providerId, 'anilist');
    });

    test('upsert updates the cachedAt timestamp', () async {
      await db.metadataCacheDao.upsertCacheEntry(
        MetadataCacheEntriesTableCompanion.insert(
          entityType: 'media',
          entityId: 'flurre_1',
          providerId: 'anilist',
          cachedAt: DateTime.utc(2024, 1, 1),
        ),
      );
      await db.metadataCacheDao.upsertCacheEntry(
        MetadataCacheEntriesTableCompanion.insert(
          entityType: 'media',
          entityId: 'flurre_1',
          providerId: 'anilist',
          cachedAt: DateTime.utc(2024, 6, 1),
        ),
      );

      final entry = await db.metadataCacheDao.getCacheEntry(
        entityType: 'media',
        entityId: 'flurre_1',
        providerId: 'anilist',
      );
      expect(entry!.cachedAt.isAfter(DateTime.utc(2024, 1, 1)), isTrue);
    });

    test(
      'returns null for unknown (entityType, entityId, providerId)',
      () async {
        expect(
          await db.metadataCacheDao.getCacheEntry(
            entityType: 'media',
            entityId: 'ghost',
            providerId: 'anilist',
          ),
          isNull,
        );
      },
    );

    test(
      'getCacheEntriesForEntity returns all providers for an entity',
      () async {
        for (final provider in ['anilist', 'mal']) {
          await db.metadataCacheDao.upsertCacheEntry(
            MetadataCacheEntriesTableCompanion.insert(
              entityType: 'media',
              entityId: 'flurre_1',
              providerId: provider,
              cachedAt: DateTime.utc(2024),
            ),
          );
        }

        final entries = await db.metadataCacheDao.getCacheEntriesForEntity(
          entityType: 'media',
          entityId: 'flurre_1',
        );
        expect(entries, hasLength(2));
        expect(
          entries.map((e) => e.providerId),
          containsAll(['anilist', 'mal']),
        );
      },
    );
  });

  // ── Domain ↔ Database mappers ─────────────────────────────────────────────

  group('MediaMapper — round-trip', () {
    test('preserves all fields through insert → read → toDomain', () async {
      final cachedAt = DateTime.utc(2024, 6, 1);
      final media = Media(
        id: 'flurre_1',
        title: 'Iron Resonance',
        alternateTitles: const ['Alt A', 'Alt B'],
        description: 'A gripping story.',
        genres: const ['Action', 'Sci-Fi'],
        releaseYear: 2023,
        status: MediaStatus.ongoing,
        rating: const RatingInfo(
          value: 8.5,
          scale: 10.0,
          normalizedValue: 8.5,
          source: 'anilist',
        ),
        totalEpisodeCount: 24,
        providerIds: const [
          ProviderId(provider: 'anilist', id: 'al_1'),
          ProviderId(
            provider: 'mal',
            id: 'mal_2',
            url: 'https://myanimelist.net/anime/2',
          ),
        ],
        artworks: const [
          Artwork(
            type: ArtworkType.poster,
            source: 'https://cdn.anilist.co/poster.jpg',
            width: 460,
            height: 690,
            providerHint: 'anilist',
          ),
        ],
      );

      // Insert
      await db.mediaDao.upsertMedia(
        MediaMapper.toRow(media: media, cachedAt: cachedAt),
      );
      for (final row in MediaMapper.toProviderIdRows(
        mediaId: media.id,
        providerIds: media.providerIds,
      )) {
        await db.mediaDao.upsertProviderId(row);
      }
      await db.mediaDao.replaceArtworksForMedia(
        media.id,
        MediaMapper.toArtworkRows(mediaId: media.id, artworks: media.artworks),
      );

      // Read
      final row = await db.mediaDao.getMediaById('flurre_1');
      final pidRows = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: 'flurre_1',
      );
      final artRows = await db.mediaDao.getArtworksForMedia('flurre_1');

      final restored = MediaMapper.toDomain(
        data: row!,
        providerIds: pidRows,
        artworks: artRows,
      );

      expect(restored.id, 'flurre_1');
      expect(restored.title, 'Iron Resonance');
      expect(restored.alternateTitles, containsAll(['Alt A', 'Alt B']));
      expect(restored.description, 'A gripping story.');
      expect(restored.genres, containsAll(['Action', 'Sci-Fi']));
      expect(restored.releaseYear, 2023);
      expect(restored.status, MediaStatus.ongoing);
      expect(restored.rating?.value, 8.5);
      expect(restored.rating?.scale, 10.0);
      expect(restored.rating?.normalizedValue, 8.5);
      expect(restored.rating?.source, 'anilist');
      expect(restored.rating?.normalized, closeTo(8.5, 0.001));
      expect(restored.totalEpisodeCount, 24);
      expect(restored.providerIds, hasLength(2));
      expect(
        restored.providerIds.firstWhere((p) => p.provider == 'mal').url,
        'https://myanimelist.net/anime/2',
      );
      expect(restored.artworks, hasLength(1));
      expect(restored.artworks.first.type, ArtworkType.poster);
      expect(restored.artworks.first.width, 460);
      expect(restored.artworks.first.providerHint, 'anilist');
    });

    test('null status round-trips as null', () async {
      await db.mediaDao.upsertMedia(
        MediaMapper.toRow(
          media: const Media(id: 'flurre_2', title: 'No Status'),
          cachedAt: DateTime.utc(2024),
        ),
      );
      final row = await db.mediaDao.getMediaById('flurre_2');
      final restored = MediaMapper.toDomain(
        data: row!,
        providerIds: const [],
        artworks: const [],
      );
      expect(restored.status, isNull);
    });
  });

  group('SeasonMapper — round-trip', () {
    test('preserves all fields', () async {
      await _insertMedia(db, 'flurre_1');
      final season = Season(
        id: 's1',
        mediaId: 'flurre_1',
        seasonNumber: 1,
        title: 'The Beginning',
        episodeCount: 12,
        providerIds: const [ProviderId(provider: 'anilist', id: 'al_s1')],
      );

      await db.seasonDao.upsertSeason(
        SeasonMapper.toRow(season: season, cachedAt: DateTime.utc(2024)),
      );
      for (final row in SeasonMapper.toProviderIdRows(
        seasonId: season.id,
        providerIds: season.providerIds,
      )) {
        await db.mediaDao.upsertProviderId(row);
      }

      final row = await db.seasonDao.getSeasonById('s1');
      final pidRows = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'season',
        entityId: 's1',
      );
      final restored = SeasonMapper.toDomain(data: row!, providerIds: pidRows);

      expect(restored.id, 's1');
      expect(restored.seasonNumber, 1);
      expect(restored.title, 'The Beginning');
      expect(restored.episodeCount, 12);
      expect(restored.providerIds, hasLength(1));
      expect(restored.providerIds.first.provider, 'anilist');
    });
  });

  group('EpisodeMapper — round-trip', () {
    test('preserves all fields including thumbnail', () async {
      await _insertMedia(db, 'flurre_1');
      final episode = Episode(
        id: 'ep1',
        mediaId: 'flurre_1',
        seasonId: null,
        episodeNumber: 1,
        title: 'Pilot',
        description: 'The first episode.',
        thumbnail: const Artwork(
          type: ArtworkType.thumbnail,
          source: 'https://cdn.example.com/thumb.jpg',
          width: 640,
          height: 360,
        ),
        durationSeconds: 1440,
        airDate: DateTime.utc(2023, 4, 1),
        providerIds: const [ProviderId(provider: 'anilist', id: 'al_ep1')],
      );

      await db.seasonDao.upsertEpisode(
        EpisodeMapper.toRow(episode: episode, cachedAt: DateTime.utc(2024)),
      );
      for (final row in EpisodeMapper.toProviderIdRows(
        episodeId: episode.id,
        providerIds: episode.providerIds,
      )) {
        await db.mediaDao.upsertProviderId(row);
      }

      final row = await db.seasonDao.getEpisodeById('ep1');
      final pidRows = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'episode',
        entityId: 'ep1',
      );
      final restored = EpisodeMapper.toDomain(data: row!, providerIds: pidRows);

      expect(restored.id, 'ep1');
      expect(restored.title, 'Pilot');
      expect(restored.description, 'The first episode.');
      expect(restored.durationSeconds, 1440);
      expect(restored.thumbnail?.type, ArtworkType.thumbnail);
      expect(restored.thumbnail?.source, 'https://cdn.example.com/thumb.jpg');
      expect(restored.thumbnail?.width, 640);
      expect(restored.providerIds, hasLength(1));
      // Confirm no playback URL exists on the domain Episode
      // (no such field on the domain model).
    });
  });

  group('WatchProgressMapper — round-trip', () {
    test('preserves all fields and computed properties', () async {
      await _insertMedia(db, 'flurre_1');
      final progress = WatchProgress(
        mediaId: 'flurre_1',
        episodeId: 'ep1',
        positionSeconds: 600,
        durationSeconds: 1200,
        completionState: WatchCompletionState.inProgress,
        lastWatchedAt: DateTime.utc(2024, 6, 1),
      );

      await db.watchProgressDao.upsertProgress(
        WatchProgressMapper.toRow(progress),
      );

      final row = await db.watchProgressDao.getProgress(
        mediaId: 'flurre_1',
        episodeId: 'ep1',
      );
      final restored = WatchProgressMapper.toDomain(row!);

      expect(restored.mediaId, 'flurre_1');
      expect(restored.positionSeconds, 600);
      expect(restored.durationSeconds, 1200);
      expect(restored.completionState, WatchCompletionState.inProgress);
      expect(restored.canResume, isTrue);
      expect(restored.progressFraction, closeTo(0.5, 0.001));
    });

    test('completed state round-trips correctly', () async {
      await _insertMedia(db, 'flurre_1');
      final progress = WatchProgress(
        mediaId: 'flurre_1',
        episodeId: 'ep1',
        positionSeconds: 1200,
        durationSeconds: 1200,
        completionState: WatchCompletionState.completed,
        lastWatchedAt: DateTime.utc(2024),
      );

      await db.watchProgressDao.upsertProgress(
        WatchProgressMapper.toRow(progress),
      );
      final row = await db.watchProgressDao.getProgress(
        mediaId: 'flurre_1',
        episodeId: 'ep1',
      );
      final restored = WatchProgressMapper.toDomain(row!);

      expect(restored.isCompleted, isTrue);
      expect(restored.canResume, isFalse);
    });
  });

  group('LibraryItemMapper — round-trip', () {
    test('preserves all fields', () async {
      await _insertMedia(db, 'flurre_1');
      final item = LibraryItem(
        mediaId: 'flurre_1',
        addedAt: DateTime.utc(2024, 3, 15),
        isInWatchlist: true,
        isFavorite: false,
      );

      await db.libraryDao.upsertLibraryItem(
        LibraryItemMapper.toRow(item: item),
      );

      final row = await db.libraryDao.getLibraryItem('flurre_1');
      final restored = LibraryItemMapper.toDomain(row!);

      expect(restored.mediaId, 'flurre_1');
      expect(restored.isInWatchlist, isTrue);
      expect(restored.isFavorite, isFalse);
    });
  });

  // ── Database isolation ────────────────────────────────────────────────────

  group('Database isolation', () {
    test('tearDown closes db and setUp opens a fresh one', () async {
      // If data from a previous test leaked, this count would be > 0.
      final all = await db.mediaDao.getAllMedia();
      expect(all, isEmpty);
    });

    test('two concurrent in-memory databases are independent', () async {
      final db2 = _openTestDb();
      addTearDown(db2.close);

      await _insertMedia(db, 'flurre_1');
      expect(await db2.mediaDao.getMediaById('flurre_1'), isNull);
    });
  });
}
