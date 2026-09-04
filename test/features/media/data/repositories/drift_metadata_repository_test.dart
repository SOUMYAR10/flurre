// ignore_for_file: avoid_relative_lib_imports

import 'package:drift/drift.dart' show driftRuntimeOptions, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/data/database/app_database.dart';
import 'package:flurre/features/media/data/repositories/drift_metadata_repository.dart';
import 'package:flurre/features/media/data/repositories/metadata_cache_policy.dart';
import 'package:flurre/features/media/domain/artwork.dart';
import 'package:flurre/features/media/domain/episode.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flurre/features/media/domain/provider_id.dart';
import 'package:flurre/features/media/domain/providers/episode_metadata_provider.dart';
import 'package:flurre/features/media/domain/providers/metadata_provider.dart';
import 'package:flurre/features/media/domain/providers/provider_identity.dart';
import 'package:flurre/features/media/domain/rating_info.dart';
import 'package:flurre/features/media/domain/season.dart';
import 'package:flurre/features/media/domain/services/provider_registry.dart';

/// An AniList-shaped fake: same ID conventions (`anilist:<n>`), same
/// capability surface, fully offline. Counts every provider invocation.
class _FakeAnilistProvider
    implements MetadataProvider, EpisodeMetadataProvider {
  _FakeAnilistProvider();

  @override
  ProviderIdentity identity = const ProviderIdentity(
    providerId: 'anilist',
    displayName: 'Fake AniList',
    capabilities: {
      ProviderCapability.search,
      ProviderCapability.metadata,
      ProviderCapability.artwork,
      ProviderCapability.episodes,
    },
  );

  /// Returned by [getMedia]; null means "not found".
  Media? media;

  /// Thrown by [getMedia] when non-null (AppError or raw).
  Object? getMediaError;

  /// Thrown by [getEpisodes] when non-null.
  Object? getEpisodesError;

  List<Episode> episodes = const [];

  int searchCalls = 0;
  int getMediaCalls = 0;
  int getEpisodesCalls = 0;

  @override
  Future<List<Media>> search(String query) async {
    searchCalls++;
    final m = media;
    return m != null ? [m] : const [];
  }

  @override
  Future<Media?> getMedia(String providerMediaId) async {
    getMediaCalls++;
    final error = getMediaError;
    if (error != null) throw error;
    return media;
  }

  @override
  Future<List<Episode>> getEpisodes(String providerMediaId) async {
    getEpisodesCalls++;
    final error = getEpisodesError;
    if (error != null) throw error;
    return episodes;
  }

  @override
  Future<List<Episode>> getEpisodesForSeason(String seasonId) async {
    return const [];
  }

  @override
  Future<Episode?> getEpisode(String providerMediaId, int episodeNumber) async {
    final eps = await getEpisodes(providerMediaId);
    return eps.isEmpty ? null : eps.first; // Naive fake
  }

  @override
  Future<Episode?> getEpisodeById(String episodeId) async => null;
}

const _mediaId = 'anilist:123';

Media _media({
  String title = 'Celestial Vanguard',
  List<ProviderId> providerIds = const [
    ProviderId(
      provider: 'anilist',
      id: '123',
      url: 'https://anilist.co/anime/123',
    ),
  ],
  List<Season> seasons = const [],
}) {
  return Media(
    id: _mediaId,
    title: title,
    description: 'A gripping story.',
    genres: const ['Action'],
    releaseYear: 2023,
    status: MediaStatus.ongoing,
    rating: const RatingInfo(
      value: 85,
      scale: 100.0,
      normalizedValue: 8.5,
      source: 'anilist',
    ),
    totalEpisodeCount: 12,
    artworks: const [
      Artwork(
        type: ArtworkType.poster,
        source: 'https://cdn.example.com/poster.jpg',
        width: 460,
        height: 690,
      ),
      Artwork(
        type: ArtworkType.banner,
        source: 'https://cdn.example.com/banner.jpg',
      ),
    ],
    seasons: seasons,
    providerIds: providerIds,
  );
}

Season _season() => Season(
  id: '$_mediaId:s1',
  mediaId: _mediaId,
  seasonNumber: 1,
  title: 'Season One',
  episodeCount: 12,
  providerIds: const [ProviderId(provider: 'anilist', id: '123')],
);

List<Episode> _episodes(String seasonId) => List.generate(
  12,
  (i) => Episode(
    id: '$_mediaId:ep${i + 1}',
    mediaId: _mediaId,
    seasonId: seasonId,
    episodeNumber: i + 1,
    providerIds: const [ProviderId(provider: 'anilist', id: '123')],
  ),
);

void main() {
  // Verified false positive, scoped to this test process only (see
  // database_test.dart): drift's debug warning counts live instances of
  // AppDatabase and cannot inspect executor identity.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late _FakeAnilistProvider provider;
  late ProviderRegistry registry;
  late DriftMetadataRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    provider = _FakeAnilistProvider();
    registry = ProviderRegistry()
      ..registerMetadataProvider(provider)
      ..registerEpisodeMetadataProvider(provider);

    repo = DriftMetadataRepository(
      registry: registry,
      mediaDao: db.mediaDao,
      seasonDao: db.seasonDao,
      metadataCacheDao: db.metadataCacheDao,
    );
  });

  Future<void> seedCache(
    DateTime cachedAt, {
    String title = 'Old Title',
    String description = 'Mock Description',
  }) async {
    await db.mediaDao.upsertMedia(
      MediaCacheTableCompanion.insert(
        id: _mediaId,
        title: title,
        description: Value(description),
        cachedAt: cachedAt,
        updatedAt: cachedAt,
      ),
    );
    await db.seasonDao.upsertSeason(
      SeasonsTableCompanion.insert(
        id: 'anilist:s1',
        mediaId: _mediaId,
        seasonNumber: 1,
        cachedAt: cachedAt,
        updatedAt: cachedAt,
      ),
    );
    await db.metadataCacheDao.upsertCacheEntry(
      MetadataCacheEntriesTableCompanion.insert(
        entityType: 'media',
        entityId: _mediaId,
        providerId: 'anilist',
        cachedAt: cachedAt,
      ),
    );
  }

  group('MetadataCachePolicy', () {
    const policy = MetadataCachePolicy();

    test('null timestamp is missing', () {
      expect(policy.classify(null), CacheState.missing);
    });

    test('recent timestamp is fresh', () {
      expect(policy.classify(DateTime.now().toUtc()), CacheState.fresh);
    });

    test('timestamp beyond TTL is stale', () {
      final old = DateTime.now().toUtc().subtract(const Duration(hours: 25));
      expect(policy.classify(old), CacheState.stale);
    });
  });

  group('DriftMetadataRepository — getMedia', () {
    test('1. cache miss → provider called once → data persisted', () async {
      provider.media = _media(seasons: [_season()]);
      provider.episodes = _episodes('$_mediaId:s1');

      final result = await repo.getMedia('anilist', '123');

      expect(result, isNotNull);
      expect(result!.title, 'Celestial Vanguard');
      expect(provider.getMediaCalls, 1);

      final row = await db.mediaDao.getMediaById(_mediaId);
      expect(row, isNotNull);
      final pids = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: _mediaId,
      );
      expect(pids, hasLength(1));
      final entry = await db.metadataCacheDao.getCacheEntry(
        entityType: 'media',
        entityId: _mediaId,
        providerId: 'anilist',
      );
      expect(entry, isNotNull);
    });

    test(
      '2. fresh cache → provider NOT called, cached model returned',
      () async {
        await seedCache(DateTime.now().toUtc(), title: 'Cached Title');

        final result = await repo.getMedia('anilist', '123');

        expect(result, isNotNull);
        expect(result!.title, 'Cached Title');
        expect(provider.getMediaCalls, 0);
        expect(provider.getEpisodesCalls, 0);
      },
    );

    test('3. stale cache → provider called', () async {
      await seedCache(
        DateTime.now().toUtc().subtract(const Duration(hours: 48)),
      );
      provider.media = _media(title: 'Fresh Title');

      final result = await repo.getMedia('anilist', '123');

      expect(result!.title, 'Fresh Title');
      expect(provider.getMediaCalls, 1);
    });

    test('4. stale cache + provider success → cache refreshed', () async {
      final staleTime = DateTime.utc(2020, 1, 1);
      await seedCache(staleTime, title: 'Old Title');
      provider.media = _media(title: 'New Title');

      final result = await repo.getMedia('anilist', '123');

      expect(result!.title, 'New Title');
      expect((await db.mediaDao.getMediaById(_mediaId))!.title, 'New Title');
      final entry = await db.metadataCacheDao.getCacheEntry(
        entityType: 'media',
        entityId: _mediaId,
        providerId: 'anilist',
      );
      expect(entry!.cachedAt.isAfter(staleTime), isTrue);
    });

    test('5. stale cache + provider failure → stale data returned', () async {
      await seedCache(
        DateTime.now().toUtc().subtract(const Duration(hours: 48)),
        title: 'Old Title',
      );
      provider.getMediaError = const NetworkError('offline');

      final result = await repo.getMedia('anilist', '123');

      expect(result, isNotNull);
      expect(result!.title, 'Old Title');
      expect(provider.getMediaCalls, 1);
    });

    test('6. missing cache + provider failure → error propagated', () async {
      provider.getMediaError = const NetworkError('offline');

      await expectLater(
        repo.getMedia('anilist', '123'),
        throwsA(isA<NetworkError>()),
      );
      expect(provider.getMediaCalls, 1);
    });

    test('6b. non-AppError provider failure → UnknownError', () async {
      provider.getMediaError = Exception('boom');

      await expectLater(
        repo.getMedia('anilist', '123'),
        throwsA(isA<UnknownError>()),
      );
    });

    test('7. provider returns no result → null, nothing persisted', () async {
      provider.media = null;

      final result = await repo.getMedia('anilist', '123');

      expect(result, isNull);
      expect(provider.getMediaCalls, 1);
      expect(await db.mediaDao.getAllMedia(), isEmpty);
      expect(
        await db.metadataCacheDao.getCacheEntry(
          entityType: 'media',
          entityId: _mediaId,
          providerId: 'anilist',
        ),
        isNull,
      );
    });

    test('8. multiple provider IDs persisted without duplication', () async {
      provider.media = _media(
        providerIds: const [
          ProviderId(provider: 'anilist', id: '123'),
          ProviderId(provider: 'mal', id: '456', url: 'https://mal/456'),
        ],
      );

      await repo.getMedia('anilist', '123');
      var pids = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: _mediaId,
      );
      expect(pids, hasLength(2));

      // A second fetch (forced refresh) must not duplicate rows.
      await db.metadataCacheDao.upsertCacheEntry(
        MetadataCacheEntriesTableCompanion.insert(
          entityType: 'media',
          entityId: _mediaId,
          providerId: 'anilist',
          cachedAt: DateTime.utc(2000),
        ),
      );
      await repo.getMedia('anilist', '123');

      pids = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: _mediaId,
      );
      expect(pids, hasLength(2));
      expect(provider.getMediaCalls, 2);
    });

    test('9. artwork persisted and replaced without duplicates', () async {
      provider.media = _media();
      await repo.getMedia('anilist', '123');
      expect(await db.mediaDao.getArtworksForMedia(_mediaId), hasLength(2));

      // Force a second refresh.
      await db.metadataCacheDao.upsertCacheEntry(
        MetadataCacheEntriesTableCompanion.insert(
          entityType: 'media',
          entityId: _mediaId,
          providerId: 'anilist',
          cachedAt: DateTime.utc(2000),
        ),
      );
      await repo.getMedia('anilist', '123');

      final artworks = await db.mediaDao.getArtworksForMedia(_mediaId);
      expect(artworks, hasLength(2));
      expect(artworks.map((a) => a.type), containsAll(['poster', 'banner']));
    });

    test('10. seasons and episodes persisted with relationships', () async {
      provider.media = _media(seasons: [_season()]);
      provider.episodes = _episodes('$_mediaId:s1');

      final result = await repo.getMedia('anilist', '123');

      expect(provider.getEpisodesCalls, 1);
      final seasons = await db.seasonDao.getSeasonsForMedia(_mediaId);
      expect(seasons, hasLength(1));
      expect(seasons.first.title, 'Season One');

      final eps = await db.seasonDao.getEpisodesForSeason('$_mediaId:s1');
      expect(eps, hasLength(12));

      final seasonPids = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'season',
        entityId: '$_mediaId:s1',
      );
      expect(seasonPids, hasLength(1));
      final episodePids = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'episode',
        entityId: '$_mediaId:ep1',
      );
      expect(episodePids, hasLength(1));

      // Cached read path reconstructs the full aggregate.
      final cached = await repo.getMedia('anilist', '123');
      expect(cached!.seasons, hasLength(1));
      expect(cached.seasons.first.title, 'Season One');
      expect(result!.seasons.first.id, '$_mediaId:s1');
    });

    test('10b. episode fetch failure does not discard fetched media', () async {
      provider.media = _media();
      provider.getEpisodesError = const NetworkError('schedule unavailable');

      final result = await repo.getMedia('anilist', '123');

      expect(result, isNotNull);
      expect(provider.getMediaCalls, 1);
      expect(provider.getEpisodesCalls, 1);
    });

    test('11. cache timestamps recorded per entity and provider', () async {
      provider.media = _media();
      final before = DateTime.now();

      await repo.getMedia('anilist', '123');

      final entry = await db.metadataCacheDao.getCacheEntry(
        entityType: 'media',
        entityId: _mediaId,
        providerId: 'anilist',
      );
      expect(entry, isNotNull);
      final delta = entry!.cachedAt.difference(before).abs();
      expect(delta < const Duration(minutes: 1), isTrue);
    });

    test('12. repeated requests do not create duplicates', () async {
      provider.media = _media(seasons: [_season()]);

      await repo.getMedia('anilist', '123');
      await repo.getMedia('anilist', '123'); // served from fresh cache

      expect(provider.getMediaCalls, 1); // second hit was a cache hit
      expect(await db.mediaDao.getAllMedia(), hasLength(1));
      expect(await db.mediaDao.getArtworksForMedia(_mediaId), hasLength(2));
      expect(await db.seasonDao.getSeasonsForMedia(_mediaId), hasLength(1));
      final pids = await db.mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: _mediaId,
      );
      expect(pids, hasLength(1));
    });

    test('unknown provider → null, no provider interaction', () async {
      final result = await repo.getMedia('nonexistent', '42');
      expect(result, isNull);
      expect(provider.getMediaCalls, 0);
    });
  });

  group('DriftMetadataRepository — search', () {
    test('delegates to the orchestrator without duplicating its job', () async {
      provider.media = _media();

      final aggregated = await repo.search('celestial');

      expect(provider.searchCalls, 1);
      expect(aggregated.providerResults, hasLength(1));
      expect(aggregated.allMedia.first.title, 'Celestial Vanguard');
      // Search must not touch the cache.
      expect(await db.mediaDao.getAllMedia(), isEmpty);
      expect(provider.getMediaCalls, 0);
    });
  });

  group('DriftMetadataRepository - resolve', () {
    test('returns resolved list with provider id provenance', () async {
      provider.media = _media();

      final resolved = await repo.resolve(await repo.search('celestial'));

      expect(resolved.isNotEmpty, isTrue);
      expect(resolved.first.media.title, 'Celestial Vanguard');
      expect(resolved.first.provenance['anilist'], '123');
    });

    test('empty results -> empty list', () async {
      provider.media = null;

      final resolved = await repo.resolve(await repo.search('nothing'));

      expect(resolved, isEmpty);
    });
  });
}
