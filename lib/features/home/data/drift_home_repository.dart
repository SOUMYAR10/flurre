import '../../../data/database/daos/library_dao.dart';
import '../../../data/database/daos/watch_progress_dao.dart';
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
  });

  final RecommendationRepository recommendationRepository;
  final MetadataRepository metadataRepository;
  final WatchProgressDao watchProgressDao;
  final LibraryDao libraryDao;

  @override
  Future<List<Media>> getFeatured() async {
    try {
      return await recommendationRepository.getTrending(limit: 5);
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<Media>> getContinueWatching() async {
    try {
      final progressEntries = await watchProgressDao.getRecentlyWatched();
      if (progressEntries.isEmpty) return [];

      // Collect unique media IDs from progress entries
      final mediaIds = progressEntries
          .map((e) => e.mediaId)
          .toSet()
          .toList();

      final results = <Media>[];
      for (final internalId in mediaIds) {
        final parts = _parseInternalId(internalId);
        if (parts == null) continue;
        try {
          final media = await metadataRepository.getMedia(
            parts.$1,
            parts.$2,
          );
          if (media != null) results.add(media);
        } catch (_) {
          // Skip items we can't load
        }
      }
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

      final results = <Media>[];
      for (final item in libraryItems) {
        final parts = _parseInternalId(item.mediaId);
        if (parts == null) continue;
        try {
          final media = await metadataRepository.getMedia(
            parts.$1,
            parts.$2,
          );
          if (media != null) results.add(media);
        } catch (_) {
          // Skip items we can't load
        }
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
