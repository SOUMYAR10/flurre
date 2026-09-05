import 'package:drift/drift.dart';

import '../../../../core/error/app_error.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/database/daos/media_dao.dart';
import '../../../../data/database/daos/metadata_cache_dao.dart';
import '../../../../data/database/daos/season_dao.dart';
import '../../../../data/database/mappers/episode_mapper.dart';
import '../../../../data/database/mappers/media_mapper.dart';
import '../../../../data/database/mappers/season_mapper.dart';
import '../../domain/episode.dart';
import '../../domain/media.dart';
import '../../domain/provider_capability.dart';
import '../../domain/providers/episode_metadata_provider.dart';
import '../../domain/providers/metadata_provider.dart';
import '../../domain/repositories/metadata_repository.dart';
import '../../domain/services/metadata_resolver.dart';
import '../../domain/services/metadata_search_orchestrator.dart';
import '../../domain/services/provider_registry.dart';
import '../../domain/season.dart';
import '../../domain/value_objects/provider_preference.dart';
import '../../domain/value_objects/search_result.dart';
import '../../domain/services/canonical_metadata_resolver.dart';
import 'metadata_cache_policy.dart';

/// Drift-backed implementation of [MetadataRepository].
///
/// Flow: provider → repository → Drift cache → domain models.
/// Freshness decisions are delegated to [MetadataCachePolicy]; persistence
/// uses the Phase 7A DAOs and mappers. Drift row types never leave this
/// file.
class DriftMetadataRepository implements MetadataRepository {
  DriftMetadataRepository({
    required this.registry,
    required this.mediaDao,
    required this.seasonDao,
    required this.metadataCacheDao,
    this.policy = const MetadataCachePolicy(),
  });

  final ProviderRegistry registry;
  final MediaDao mediaDao;
  final SeasonDao seasonDao;
  final MetadataCacheDao metadataCacheDao;
  final MetadataCachePolicy policy;

  /// Derives the stable Flurre-internal ID from a provider-specific one.
  ///
  /// Convention: `'$providerId:$providerMediaId'` (matches the ID format
  /// produced by every provider mapper, e.g. AniList's `anilist:123`).
  static String internalIdOf(String providerId, String providerMediaId) =>
      '$providerId:$providerMediaId';

  // ── Search ────────────────────────────────────────────────────────────────

  @override
  Future<AggregatedSearchResult> search(
    String query, {
    ProviderPreference? preference,
  }) {
    // Search is delegated to the orchestrator — the repository must not
    // duplicate its multi-provider fan-out job. A per-call orchestrator
    // instance carries the optional preference.
    return MetadataSearchOrchestrator(
      registry: registry,
      preference: preference,
    ).search(query);
  }

  // ── Media lookup (cached read path) ───────────────────────────────────────

  @override
  Future<Media?> getMedia(
    String providerId,
    String providerMediaId, {
    bool allowRefresh = true,
  }) async {
    final internalId = internalIdOf(providerId, providerMediaId);
    final provider = registry.getMetadataProvider(providerId);
    if (provider == null) {
      // e.g. crunchyroll watchlist - no metadata provider, serve cached title
      return _readCachedMedia(internalId);
    }

    final existingId = await _guardDb(
      () => mediaDao.getCanonicalId(providerId, providerMediaId),
    );
    final resolvedId = existingId ?? internalId;

    final entry = await _guardDb(
      () => metadataCacheDao.getCacheEntry(
        entityType: 'media',
        entityId: resolvedId,
        providerId: providerId,
      ),
    );
    final state = policy.classify(entry?.cachedAt);

    String fetchProviderId = resolvedId.split(':').first;
    String fetchProviderMediaId = resolvedId.split(':').sublist(1).join(':');

    // Prefer Crunchyroll if it exists in the canonical cluster
    const pref = ProviderPreference(
      primaryProviderId: 'crunchyroll',
      secondaryProviderIds: ['anilist'],
    );
    final knownProviderIds = await _guardDb(
      () => mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: resolvedId,
      ),
    );
    if (knownProviderIds.isNotEmpty) {
      final sorted = List.of(knownProviderIds)
        ..sort((a, b) {
          final scoreA = a.provider == pref.primaryProviderId
              ? 0
              : pref.secondaryProviderIds.contains(a.provider)
              ? pref.secondaryProviderIds.indexOf(a.provider) + 1
              : 999;
          final scoreB = b.provider == pref.primaryProviderId
              ? 0
              : pref.secondaryProviderIds.contains(b.provider)
              ? pref.secondaryProviderIds.indexOf(b.provider) + 1
              : 999;
          return scoreA.compareTo(scoreB);
        });
      fetchProviderId = sorted.first.provider;
      fetchProviderMediaId = sorted.first.providerSpecificId;
    }

    final actualProvider =
        registry.getMetadataProvider(fetchProviderId) ?? provider;
    final targetId = '$fetchProviderId:$fetchProviderMediaId';

    if (state == CacheState.stale) {
      if (!allowRefresh) {
        final cached = await _readCachedMedia(targetId);
        if (cached != null) return cached;
      }
      try {
        return await _fetchAndPersist(actualProvider, fetchProviderMediaId);
      } on AppError {
        // Refresh failed - serve stale cached data when we have it.
        final cached = await _readCachedMedia(targetId);
        if (cached != null) return cached;
        rethrow;
      }
    }

    if (state == CacheState.fresh) {
      final cached = await _readCachedMedia(targetId);
      // A cache entry without its media row is an inconsistent state;
      // treat it as missing and fetch.
      if (cached != null) {
        // Treat media without a description as a placeholder needing a refresh,
        // because initial imports (like CR) only fetch the title and poster.
        // Also force refresh if the provider supports episodes but seasons are missing.
        final hasEpisodesCapability = actualProvider.identity.capabilities
            .contains(ProviderCapability.episodes);
        final isPlaceholder =
            cached.description == null ||
            cached.description!.isEmpty ||
            (hasEpisodesCapability && cached.seasons.isEmpty);
        if (!isPlaceholder) return cached;
        if (!allowRefresh) return cached;
        try {
          final refreshed = await _fetchAndPersist(
            actualProvider,
            fetchProviderMediaId,
          );
          if (refreshed != null) return refreshed;
        } catch (_) {
          // If refresh fails, fallback to placeholder
          return cached;
        }
      }
    }

    if (!allowRefresh) {
      final cached = await _readCachedMedia(targetId);
      if (cached != null) return cached;
      // If we couldn't find the preferred targetId, fallback to the original resolvedId
      final fallbackCached = await _readCachedMedia(resolvedId);
      if (fallbackCached != null) return fallbackCached;
      return null;
    }

    return _fetchAndPersist(actualProvider, fetchProviderMediaId);
  }

  // ── Resolution ────────────────────────────────────────────────────────────

  @override
  Future<List<ResolvedMedia>> resolve(AggregatedSearchResult result) async {
    final resolver = CanonicalMetadataResolver(
      preference: null,
      lookupCanonicalId: mediaDao.getCanonicalId,
    );
    final resolvedList = await resolver.resolve(result.providerResults);

    // Persist discovered provider ID mappings to the database so that subsequent
    // getMedia() calls will route to the same canonical identity.
    await _guardDb(() async {
      await mediaDao.transaction(() async {
        for (final resolved in resolvedList) {
          final canonicalId = resolved.media.id;
          for (final pid in resolved.media.providerIds) {
            await mediaDao.upsertProviderId(
              ProviderIdsTableCompanion.insert(
                entityType: 'media',
                entityId: canonicalId,
                provider: pid.provider,
                providerSpecificId: pid.id,
                url: Value(pid.url),
              ),
            );
          }
        }
      });
    });

    return resolvedList;
  }

  // ── Provider fetch + persistence ──────────────────────────────────────────

  Future<Media?> _fetchAndPersist(
    MetadataProvider provider,
    String providerMediaId,
  ) async {
    // AppError subtypes (network failure, not-found semantics, malformed
    // IDs) propagate unchanged; anything else is normalized below.
    final Media? media;
    try {
      media = await provider.getMedia(providerMediaId);
    } on AppError {
      rethrow;
    } catch (e, s) {
      Error.throwWithStackTrace(
        UnknownError(
          'Provider "${provider.identity.providerId}" failed unexpectedly: $e',
        ),
        s,
      );
    }
    if (media == null) return null;

    // Episode data is supplementary — a failure here must not discard the
    // successful media fetch.
    var episodes = const <Episode>[];
    final episodeProvider = provider is EpisodeMetadataProvider
        ? provider as EpisodeMetadataProvider
        : null;
    if (episodeProvider != null &&
        episodeProvider.identity.capabilities.contains(
          ProviderCapability.episodes,
        )) {
      try {
        episodes = await episodeProvider.getEpisodes(providerMediaId);
      } on AppError {
        episodes = const [];
      }
    }

    final now = DateTime.now().toUtc();
    await _persist(provider.identity.providerId, media, episodes, now);
    return media;
  }

  Future<void> _persist(
    String providerId,
    Media media,
    List<Episode> episodes,
    DateTime now,
  ) async {
    try {
      await mediaDao.attachedDatabase.transaction(() async {
        await mediaDao.upsertMedia(
          MediaMapper.toRow(media: media, cachedAt: now),
        );

        for (final row in MediaMapper.toProviderIdRows(
          mediaId: media.id,
          providerIds: media.providerIds,
        )) {
          await mediaDao.upsertProviderId(row);
        }

        // Atomic replace prevents duplicate artwork rows across refreshes.
        await mediaDao.replaceArtworksForMedia(
          media.id,
          MediaMapper.toArtworkRows(
            mediaId: media.id,
            artworks: media.artworks,
          ),
        );

        for (final season in media.seasons) {
          await seasonDao.upsertSeason(
            SeasonMapper.toRow(season: season, cachedAt: now),
          );
          for (final row in SeasonMapper.toProviderIdRows(
            seasonId: season.id,
            providerIds: season.providerIds,
          )) {
            await mediaDao.upsertProviderId(row);
          }
        }

        for (final episode in episodes) {
          await seasonDao.upsertEpisode(
            EpisodeMapper.toRow(episode: episode, cachedAt: now),
          );
          for (final row in EpisodeMapper.toProviderIdRows(
            episodeId: episode.id,
            providerIds: episode.providerIds,
          )) {
            await mediaDao.upsertProviderId(row);
          }
        }

        await metadataCacheDao.upsertCacheEntry(
          MetadataCacheEntriesTableCompanion.insert(
            entityType: 'media',
            entityId: media.id,
            providerId: providerId,
            cachedAt: now,
          ),
        );
      });
    } catch (e, s) {
      Error.throwWithStackTrace(
        DatabaseError('Failed to persist metadata for "${media.id}": $e'),
        s,
      );
    }
  }

  // ── Cached reads ──────────────────────────────────────────────────────────

  Future<Media?> _readCachedMedia(String internalId) async {
    final row = await _guardDb(() => mediaDao.getMediaById(internalId));
    if (row == null) return null;

    final providerIdRows = await _guardDb(
      () => mediaDao.getProviderIdsForEntity(
        entityType: 'media',
        entityId: internalId,
      ),
    );
    final artworkRows = await _guardDb(
      () => mediaDao.getArtworksForMedia(internalId),
    );

    final seasons = <Season>[];
    for (final seasonRow in await _guardDb(
      () => seasonDao.getSeasonsForMedia(internalId),
    )) {
      final seasonPidRows = await _guardDb(
        () => mediaDao.getProviderIdsForEntity(
          entityType: 'season',
          entityId: seasonRow.id,
        ),
      );
      seasons.add(
        SeasonMapper.toDomain(data: seasonRow, providerIds: seasonPidRows),
      );
    }

    return _guardDb(
      () async => MediaMapper.toDomain(
        data: row,
        providerIds: providerIdRows,
        artworks: artworkRows,
        seasons: seasons,
      ),
    );
  }

  @override
  Future<void> invalidateCache(
    String providerId,
    String providerMediaId,
  ) async {
    final internalId = internalIdOf(providerId, providerMediaId);
    final existingId = await _guardDb(
      () => mediaDao.getCanonicalId(providerId, providerMediaId),
    );
    final resolvedId = existingId ?? internalId;

    await _guardDb(() async {
      await metadataCacheDao.deleteCacheEntriesForEntity(
        entityType: 'media',
        entityId: resolvedId,
      );
    });
  }

  @override
  Future<List<Episode>> getEpisodes(
    String providerId,
    String providerMediaId,
  ) async {
    final provider = registry.getEpisodeMetadataProvider(providerId);
    if (provider != null) {
      try {
        final live = await provider.getEpisodes(providerMediaId);
        if (live.isNotEmpty) return live;
      } catch (_) {}
    }
    // Fallback to cached
    try {
      final internalId = internalIdOf(providerId, providerMediaId);
      final canonical = await _guardDb(
        () => mediaDao.getCanonicalId(providerId, providerMediaId),
      );
      final lookupId = canonical ?? internalId;
      final rows = await _guardDb(
        () => seasonDao.getEpisodesForMedia(lookupId),
      );
      if (rows.isNotEmpty) {
        final episodes = <Episode>[];
        for (final row in rows) {
          final pids = await _guardDb(
            () => mediaDao.getProviderIdsForEntity(
              entityType: 'episode',
              entityId: row.id,
            ),
          );
          episodes.add(EpisodeMapper.toDomain(data: row, providerIds: pids));
        }
        if (episodes.isNotEmpty) return episodes;
      }
    } catch (_) {}
    return const [];
  }

  @override
  Future<List<Episode>> getEpisodesForSeason(
    String providerId,
    String seasonId,
  ) async {
    final provider = registry.getEpisodeMetadataProvider(providerId);
    if (provider != null) {
      try {
        final live = await provider.getEpisodesForSeason(seasonId);
        if (live.isNotEmpty) return live;
      } catch (_) {}
    }
    // Fallback to cached
    try {
      final internalSeasonId = '$providerId:$seasonId';
      final rows = await _guardDb(
        () => seasonDao.getEpisodesForSeason(internalSeasonId),
      );
      if (rows.isNotEmpty) {
        final episodes = <Episode>[];
        for (final row in rows) {
          final pids = await _guardDb(
            () => mediaDao.getProviderIdsForEntity(
              entityType: 'episode',
              entityId: row.id,
            ),
          );
          episodes.add(EpisodeMapper.toDomain(data: row, providerIds: pids));
        }
        if (episodes.isNotEmpty) return episodes;
      }
    } catch (_) {}
    return const [];
  }

  @override
  Future<Episode?> getEpisodeById(String providerId, String episodeId) async {
    final provider = registry.getEpisodeMetadataProvider(providerId);
    if (provider != null) {
      try {
        final live = await provider.getEpisodeById(episodeId);
        if (live != null) return live;
      } catch (_) {}
    }
    // Fallback to cached
    try {
      final internalEpisodeId = '$providerId:$episodeId';
      final row = await _guardDb(
        () => seasonDao.getEpisodeById(internalEpisodeId),
      );
      if (row != null) {
        final pids = await _guardDb(
          () => mediaDao.getProviderIdsForEntity(
            entityType: 'episode',
            entityId: internalEpisodeId,
          ),
        );
        return EpisodeMapper.toDomain(data: row, providerIds: pids);
      }
    } catch (_) {}
    return null;
  }

  // ── Error normalization ───────────────────────────────────────────────────

  /// Runs [body], letting [AppError]s propagate and wrapping any other
  /// failure (including drift exceptions) as [DatabaseError].
  Future<T> _guardDb<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on AppError {
      rethrow;
    } catch (e, s) {
      Error.throwWithStackTrace(
        DatabaseError('Database operation failed: $e'),
        s,
      );
    }
  }
}

