import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/media_providers.dart';
import '../domain/media.dart';
import '../domain/repositories/metadata_repository.dart';
import '../domain/episode.dart';
import 'media_detail_state.dart';

/// Creates a family of notifiers keyed by (providerId, providerMediaId).
final mediaDetailNotifierProvider =
    NotifierProvider.family<
      MediaDetailNotifier,
      MediaDetailState,
      ({String providerId, String providerMediaId})
    >(MediaDetailNotifier.new);

/// Presentation-layer notifier that drives the media detail screen.
///
/// Depends on [MetadataRepository] through Riverpod — never calls
/// AniList or any provider directly.
class MediaDetailNotifier
    extends
        FamilyNotifier<
          MediaDetailState,
          ({String providerId, String providerMediaId})
        > {
  @override
  MediaDetailState build(({String providerId, String providerMediaId}) arg) {
    // Auto-load on creation
    _load();
    return const MediaDetailLoading();
  }

  MetadataRepository get _repository => ref.read(metadataRepositoryProvider);

  Future<void> forceRefresh() async {
    state = const MediaDetailLoading();
    await _repository.invalidateCache(arg.providerId, arg.providerMediaId);
    await _load();
  }

  Future<void> _load() async {
    try {
      var media = await _repository.getMedia(
        arg.providerId,
        arg.providerMediaId,
      );
      // Enrich CR placeholders that have no details (no artwork/description) via alternative provider
      if (media != null && (media.artworks.isEmpty || media.description == null || media.description!.isEmpty)) {
        final enriched = await _enrichMedia(media);
        if (enriched != null) media = enriched;
      }
      if (media != null) {
        List<Episode> episodes = await _gatherEpisodes(media);

        state = MediaDetailLoaded(media: media, episodes: episodes);
      } else {
        state = const MediaDetailError(
          message: 'Media not found. It may have been removed.',
        );
      }
    } catch (e) {
      state = const MediaDetailError(
        message: 'Failed to load details. Please try again.',
      );
    }
  }

  Future<Media?> _enrichMedia(Media media) async {
    if (media.description != null && media.description!.isNotEmpty && media.artworks.isNotEmpty) return null;
    try {
      final res = await _repository.search(media.title).timeout(const Duration(seconds: 4));
      for (final pr in res.providerResults) {
        if (pr.provider.providerId == 'crunchyroll') continue;
        for (final m in pr.results) {
          if ((m.description != null && m.description!.isNotEmpty) || m.artworks.isNotEmpty) {
            // Only use if titles roughly match
            if (m.title.toLowerCase().contains(media.title.toLowerCase().substring(0, (media.title.length / 2).ceil()).toLowerCase()) ||
                media.title.toLowerCase().contains(m.title.toLowerCase().substring(0, (m.title.length / 2).ceil()).toLowerCase())) {
              return Media(
                id: media.id,
                title: media.title,
                alternateTitles: media.alternateTitles.isNotEmpty ? media.alternateTitles : m.alternateTitles,
                description: media.description ?? m.description,
                artworks: media.artworks.isNotEmpty ? media.artworks : m.artworks,
                genres: media.genres.isNotEmpty ? media.genres : m.genres,
                releaseYear: media.releaseYear ?? m.releaseYear,
                status: media.status ?? m.status,
                rating: media.rating ?? m.rating,
                totalEpisodeCount: media.totalEpisodeCount ?? m.totalEpisodeCount,
                seasons: media.seasons.isNotEmpty ? media.seasons : m.seasons,
                providerIds: media.providerIds,
                provenance: media.provenance ?? m.provenance,
              );
            }
          }
        }
      }
      // Fallback: use first alternative with any detail
      for (final pr in res.providerResults) {
        if (pr.provider.providerId == 'crunchyroll') continue;
        if (pr.results.isNotEmpty && pr.results.first.artworks.isNotEmpty) {
          final m = pr.results.first;
          return Media(
            id: media.id,
            title: media.title,
            alternateTitles: media.alternateTitles,
            description: media.description ?? m.description,
            artworks: media.artworks.isNotEmpty ? media.artworks : m.artworks,
            genres: media.genres.isNotEmpty ? media.genres : m.genres,
            releaseYear: media.releaseYear ?? m.releaseYear,
            status: media.status ?? m.status,
            rating: media.rating ?? m.rating,
            totalEpisodeCount: media.totalEpisodeCount ?? m.totalEpisodeCount,
            seasons: media.seasons.isNotEmpty ? media.seasons : m.seasons,
            providerIds: media.providerIds,
            provenance: media.provenance ?? m.provenance,
          );
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<Episode>> _gatherEpisodes(Media media) async {
    List<Episode> episodes = [];

    // Try the provider that owns the seasons first, so seasonIds match!
    if (media.seasons.isNotEmpty) {
      final seasonIdFull = media.seasons.first.id;
      final parts = seasonIdFull.split(':');
      final seasonProvider = parts.first;
      final realSeasonId = parts.length > 1 ? parts.sublist(1).join(':') : seasonIdFull;
      try {
        final pId = media.providerIds.firstWhere((p) => p.provider == seasonProvider);
        episodes = await _repository.getEpisodesForSeason(pId.provider, realSeasonId);
      } catch (_) {}
    }

    if (episodes.isEmpty) {
      episodes = await _bestEpisodesFromProviders(media);
    }

    // Auto-fetch from Crunchyroll via title search when current episodes lack
    // thumbnails (CR provides per-episode covers) or are empty.
    final hasThumbs = episodes.any((e) => e.thumbnail != null);
    if (episodes.isEmpty || !hasThumbs) {
      final crEps = await _tryCrunchyrollByTitle(media.title);
      if (crEps.isNotEmpty) {
        final crThumbs = crEps.where((e) => e.thumbnail != null).length;
        final curThumbs = episodes.where((e) => e.thumbnail != null).length;
        if (crEps.length > episodes.length || crThumbs > curThumbs) {
          episodes = crEps;
        } else if (episodes.isEmpty) {
          episodes = crEps;
        }
      }
    }

    return episodes;
  }

  Future<List<Episode>> _bestEpisodesFromProviders(Media media) async {
    final prefProviders = ['crunchyroll', 'anidb', 'anilist'];
    List<Episode> best = [];
    int bestThumbCount = -1;
    for (final pref in prefProviders) {
      try {
        final pId = media.providerIds.firstWhere((p) => p.provider == pref);
        final eps = await _repository.getEpisodes(pId.provider, pId.id);
        if (eps.isEmpty) continue;
        final thumbCount = eps.where((e) => e.thumbnail != null).length;
        if (thumbCount > bestThumbCount || eps.length > best.length) {
          best = eps;
          bestThumbCount = thumbCount;
        }
        // Prefer CR when it already has thumbnails
        if (pref == 'crunchyroll' && thumbCount > 0) break;
      } catch (_) {}
    }
    if (best.isNotEmpty) return best;
    // Final fallback: original arg provider
    try {
      final eps = await _repository.getEpisodes(arg.providerId, arg.providerMediaId);
      if (eps.isNotEmpty) return eps;
    } catch (_) {}
    return const [];
  }

  Future<List<Episode>> _tryCrunchyrollByTitle(String title) async {
    try {
      final result = await _repository.search(title);
      // Find CR provider results
      for (final pr in result.providerResults) {
        if (pr.provider.providerId != 'crunchyroll' || pr.results.isEmpty) continue;
        // Prefer exact title match
        for (final m in pr.results) {
          if (m.title.toLowerCase().trim() == title.toLowerCase().trim()) {
            final pid = m.providerIds.first;
            final eps = await _repository.getEpisodes(pid.provider, pid.id);
            if (eps.isNotEmpty) return eps;
          }
        }
        // Otherwise try first CR result
        final first = pr.results.first;
        final pid = first.providerIds.first;
        final eps = await _repository.getEpisodes(pid.provider, pid.id);
        if (eps.isNotEmpty) return eps;
      }
    } catch (_) {}
    return const [];
  }

  Future<void> fetchSeason(String seasonIdFull) async {
    if (state is! MediaDetailLoaded) return;
    final currentState = state as MediaDetailLoaded;
    
    if (currentState.episodes.any((e) => e.seasonId == seasonIdFull)) return;
    
    state = MediaDetailLoaded(
      media: currentState.media,
      episodes: currentState.episodes,
      isFetchingSeason: true,
    );
    
    final parts = seasonIdFull.split(':');
    final seasonProvider = parts.first;
    final realSeasonId = parts.length > 1 ? parts.sublist(1).join(':') : seasonIdFull;
    
    try {
      final pId = currentState.media.providerIds.firstWhere((p) => p.provider == seasonProvider);
      final newEpisodes = await _repository.getEpisodesForSeason(pId.provider, realSeasonId);
      
      state = MediaDetailLoaded(
        media: currentState.media,
        episodes: newEpisodes.isNotEmpty ? newEpisodes : currentState.episodes,
        isFetchingSeason: false,
      );
    } catch (_) {
      state = MediaDetailLoaded(
        media: currentState.media,
        episodes: currentState.episodes,
        isFetchingSeason: false,
      );
    }
  }

  /// Retry loading after an error.
  Future<void> retry() async {
    state = const MediaDetailLoading();
    await _load();
  }
}
