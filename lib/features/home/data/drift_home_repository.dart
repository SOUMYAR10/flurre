import '../../../data/database/daos/library_dao.dart';
import '../../media/domain/models/continue_watching_entry.dart';
import '../../media/domain/artwork.dart';
import '../../media/domain/episode.dart';
import '../../../data/database/daos/media_dao.dart';
import '../../../data/database/daos/watch_progress_dao.dart';
import '../../../data/database/mappers/media_mapper.dart';
import '../../media/domain/media.dart';
import '../../media/domain/repositories/home_repository.dart';
import '../../media/domain/repositories/metadata_repository.dart';
import '../../media/domain/repositories/recommendation_repository.dart';

/// Production implementation of [HomeRepository].
///
/// Orchestrates access to existing provider/repository infrastructure.
/// Does NOT contain HTTP logic — all network access is delegated to
/// [RecommendationRepository] and [MetadataRepository].
class DriftHomeRepository implements HomeRepository {
  DriftHomeRepository({
    required this.recommendationRepository,
    required this.metadataRepository,
    required this.watchProgressDao,
    required this.libraryDao,
    required this._mediaDao,
  });

  final RecommendationRepository recommendationRepository;
  final MetadataRepository metadataRepository;
  final WatchProgressDao watchProgressDao;
  final LibraryDao libraryDao;
  final MediaDao? _mediaDao;

  @override
  Future<List<Media>> getFeatured() async {
    try {
      return await recommendationRepository.getTrending(limit: 5);
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<ContinueWatchingEntry>> getHistory({
    int limit = 30,
    int offset = 0,
  }) async {
    try {
      final limitedEntries = await watchProgressDao
          .getRecentUniqueMediaProgress(limit: limit, offset: offset);
      if (limitedEntries.isEmpty) return [];

      final results = <ContinueWatchingEntry>[];

      // Process in chunks to avoid blocking/timeouts
      for (var i = 0; i < limitedEntries.length; i += 5) {
        final chunk = limitedEntries.skip(i).take(5);
        final futures = chunk.map((entry) async {
          final internalId = entry.mediaId;
          final parts = _parseInternalId(internalId);
          if (parts == null) return null;
          Media? resolved;
          if (_mediaDao != null) {
            try {
              final cached = await _mediaDao.getMediaById(internalId);
              if (cached != null) {
                final providerIds = await _mediaDao.getProviderIdsForEntity(
                  entityType: 'media',
                  entityId: internalId,
                );
                final artworks = await _mediaDao.getArtworksForMedia(
                  internalId,
                );
                resolved = MediaMapper.toDomain(
                  data: cached,
                  providerIds: providerIds,
                  artworks: artworks,
                  seasons: [],
                );
              }
            } catch (_) {}
          }
          resolved ??= Media(
            id: entry.mediaId,
            title: entry.mediaId,
            providerIds: [],
            artworks: [],
            seasons: [],
          );
          Episode? episode;
          double progress = 0.0;

          if (entry.episodeNumber != null) {
            episode = Episode(
              id: entry.episodeId,
              mediaId: internalId,
              episodeNumber: entry.episodeNumber!.toInt(),
              title: entry.episodeTitle,
              durationSeconds: entry.durationSeconds,
              thumbnail: entry.thumbnailUrl != null
                  ? Artwork(
                      type: ArtworkType.thumbnail,
                      source: entry.thumbnailUrl!,
                      providerHint: parts.$1,
                    )
                  : null,
            );
          }

          if (entry.completionState == 'completed' ||
              entry.completionState == 'WatchCompletionState.completed') {
            progress = 1.0;
          } else if (entry.positionSeconds > 0) {
            final dur = entry.durationSeconds ?? episode?.durationSeconds;
            if (dur != null && dur > 0) {
              progress = entry.positionSeconds / dur;
            }
          }

          return ContinueWatchingEntry(
            media: resolved,
            episode: episode,
            progress: progress.clamp(0.0, 1.0),
          );
        });

        final chunkResults = await Future.wait(futures);
        results.addAll(chunkResults.whereType<ContinueWatchingEntry>());
      }
      return results;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<ContinueWatchingEntry>> getContinueWatching({
    int limit = 30,
    int offset = 0,
  }) async {
    try {
      final limitedEntries = await watchProgressDao.getContinueWatchingProgress(
        limit: limit,
        offset: offset,
      );
      if (limitedEntries.isEmpty) return [];

      final results = <ContinueWatchingEntry>[];

      // Process in chunks to avoid blocking/timeouts
      for (var i = 0; i < limitedEntries.length; i += 5) {
        final chunk = limitedEntries.skip(i).take(5);
        final futures = chunk.map((entry) async {
          final internalId = entry.mediaId;
          final parts = _parseInternalId(internalId);
          if (parts == null) return null;

          Media? resolved;
          try {
            resolved = await metadataRepository.getMedia(
              parts.$1,
              parts.$2,
              allowRefresh: false,
            );
          } catch (_) {}

          if (resolved == null) return null;

          Episode? episode;
          double progress = 0.0;

          if (entry.episodeNumber != null) {
            episode = Episode(
              id: entry.episodeId,
              mediaId: internalId,
              episodeNumber: entry.episodeNumber!.toInt(),
              title: entry.episodeTitle,
              durationSeconds: entry.durationSeconds,
              thumbnail: entry.thumbnailUrl != null
                  ? Artwork(
                      type: ArtworkType.thumbnail,
                      source: entry.thumbnailUrl!,
                      providerHint: parts.$1,
                    )
                  : null,
            );
          }

          if (entry.completionState == 'completed' ||
              entry.completionState == 'WatchCompletionState.completed') {
            progress = 1.0;
          } else if (entry.positionSeconds > 0) {
            final dur = entry.durationSeconds ?? episode?.durationSeconds;
            if (dur != null && dur > 0) {
              progress = entry.positionSeconds / dur;
            }
          }

          results.add(
            ContinueWatchingEntry(
              media: resolved,
              episode: episode,
              progress: progress.clamp(0.0, 1.0),
            ),
          );
        });
        await Future.wait(futures);
      }

      // Re-sort results to match the original recently-watched order
      results.sort((a, b) {
        final indexA = limitedEntries.indexWhere(
          (e) => e.mediaId == a.media.id,
        );
        final indexB = limitedEntries.indexWhere(
          (e) => e.mediaId == b.media.id,
        );
        return indexA.compareTo(indexB);
      });

      return results;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<Media>> getWatchlist() async {
    try {
      final libraryItems = await libraryDao.getWatchlist();
      if (libraryItems.isEmpty) return [];

      final limitedItems = libraryItems.take(20).toList();
      final results = <Media>[];

      // Process in chunks to prevent blocking
      for (var i = 0; i < limitedItems.length; i += 5) {
        final chunk = limitedItems.skip(i).take(5);
        final futures = chunk.map((item) async {
          final internalId = item.mediaId;
          final parts = _parseInternalId(internalId);
          if (parts == null) return null;

          Media? resolved;
          try {
            resolved = await metadataRepository.getMedia(
              parts.$1,
              parts.$2,
              allowRefresh: false,
            );
          } catch (_) {}

          if (resolved != null) {
            results.add(resolved);
          }
        });
        await Future.wait(futures);
      }
      return results;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<Media>> getRecentlyWatched() async {
    try {
      return await recommendationRepository.getRecentlyUpdated(limit: 20);
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<Media>> getDiscover() async {
    try {
      return await recommendationRepository.getSeasonal(limit: 20);
    } catch (_) {
      return [];
    }
  }

  /// Parses a Flurre internal ID (e.g. "anilist:123") into (providerId, providerMediaId).
  (String, String)? _parseInternalId(String internalId) {
    final colonIndex = internalId.indexOf(':');
    if (colonIndex <= 0 || colonIndex >= internalId.length - 1) return null;
    return (
      internalId.substring(0, colonIndex),
      internalId.substring(colonIndex + 1),
    );
  }
}
