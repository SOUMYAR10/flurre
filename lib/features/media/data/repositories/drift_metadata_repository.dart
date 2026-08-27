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
  Future<Media?> getMedia(String providerId, String providerMediaId) async {
    final provider = registry.getMetadataProvider(providerId);
    if (provider == null) return null;

    final existingId = await _guardDb(() => mediaDao.getCanonicalId(providerId, providerMediaId));
    final internalId = existingId ?? internalIdOf(providerId, providerMediaId);

    final entry = await _guardDb(() => metadataCacheDao.getCacheEntry(
          entityType: 'media',
          entityId: internalId,
          providerId: providerId,
        ));
    final state = policy.classify(entry?.cachedAt);

    if (state == CacheState.stale) {
      try {
        return await _fetchAndPersist(provider, providerMediaId);
      } on AppError {
        // Refresh failed — serve stale cached data when we have it.
        final cached = await _readCachedMedia(internalId);
        if (cached != null) return cached;
        rethrow;
      }
    }

    if (state == CacheState.fresh) {
      final cached = await _readCachedMedia(internalId);
      // A cache entry without its media row is an inconsistent state;
      // treat it as missing and fetch.
      if (cached != null) return cached;
    }

    return _fetchAndPersist(provider, providerMediaId);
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
            await mediaDao.upsertProviderId(ProviderIdsTableCompanion.insert(
              entityType: 'media',
              entityId: canonicalId,
              provider: pid.provider,
              providerSpecificId: pid.id,
              url: Value(pid.url),
            ));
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
        episodeProvider.identity.capabilities
            .contains(ProviderCapability.episodes)) {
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
        await mediaDao.upsertMedia(MediaMapper.toRow(media: media, cachedAt: now));

        for (final row in MediaMapper.toProviderIdRows(
          mediaId: media.id,
          providerIds: media.providerIds,
        )) {
          await mediaDao.upsertProviderId(row);
        }

        // Atomic replace prevents duplicate artwork rows across refreshes.
        await mediaDao.replaceArtworksForMedia(
          media.id,
          MediaMapper.toArtworkRows(mediaId: media.id, artworks: media.artworks),
        );

        for (final season in media.seasons) {
          await seasonDao.upsertSeason(SeasonMapper.toRow(
            season: season,
            cachedAt: now,
          ));
          for (final row in SeasonMapper.toProviderIdRows(
            seasonId: season.id,
            providerIds: season.providerIds,
          )) {
            await mediaDao.upsertProviderId(row);
          }
        }

        for (final episode in episodes) {
          await seasonDao.upsertEpisode(EpisodeMapper.toRow(
            episode: episode,
            cachedAt: now,
          ));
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

    final providerIdRows = await _guardDb(() => mediaDao
        .getProviderIdsForEntity(entityType: 'media', entityId: internalId));
    final artworkRows =
        await _guardDb(() => mediaDao.getArtworksForMedia(internalId));

    final seasons = <Season>[];
    for (final seasonRow
        in await _guardDb(() => seasonDao.getSeasonsForMedia(internalId))) {
      final seasonPidRows = await _guardDb(() => mediaDao
          .getProviderIdsForEntity(entityType: 'season', entityId: seasonRow.id));
      seasons.add(SeasonMapper.toDomain(data: seasonRow, providerIds: seasonPidRows));
    }

    return _guardDb(() async => MediaMapper.toDomain(
          data: row,
          providerIds: providerIdRows,
          artworks: artworkRows,
          seasons: seasons,
        ));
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
      Error.throwWithStackTrace(DatabaseError('Database operation failed: $e'), s);
    }
  }
}
