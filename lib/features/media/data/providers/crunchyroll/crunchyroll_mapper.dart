import '../../../../../features/media/domain/models/account_user.dart';
import '../../../../../features/media/domain/models/crunchylist.dart';
import '../../../../../features/media/domain/models/media_list_entry.dart';
import '../../../../../features/media/domain/models/watch_progress_entry.dart';
import '../../../../../features/media/domain/provider_id.dart';
import '../../../../../features/media/domain/watch_progress.dart';
import '../../../../../features/media/domain/media.dart';
import '../../../../../features/media/domain/season.dart';
import '../../../../../features/media/domain/episode.dart';
import '../../../../../features/media/domain/artwork.dart';
import 'crunchyroll_models.dart';

/// Maps Crunchyroll DTOs to Flurre domain models.
///
/// All methods are pure functions. Provider-specific IDs are namespaced
/// as `crunchyroll:<id>` matching the Flurre ProviderId convention.
abstract final class CrunchyrollMapper {
  static const _provider = 'crunchyroll';

  // ── AccountUser ────────────────────────────────────────────────────────────

  static AccountUser toAccountUser(CrunchyrollProfile profile) {
    return AccountUser(
      providerId: _provider,
      userId: profile.accountId.isNotEmpty
          ? profile.accountId
          : profile.profileId,
      displayName: profile.username ?? profile.email ?? 'Crunchyroll User',
      avatarUrl: profile.avatar,
    );
  }

  // ── ProviderId ─────────────────────────────────────────────────────────────

  static ProviderId toProviderId(String seriesId) {
    return ProviderId(
      provider: _provider,
      id: seriesId,
      url: 'https://www.crunchyroll.com/series/$seriesId',
    );
  }

  // ── MediaListEntry from history ────────────────────────────────────────────

  /// Derives a [MediaListEntry] for a single *series* from all of its
  /// watch-history events.
  ///
  /// Date derivation:
  /// - [startedAt]   = earliest `lastModified` timestamp across episodes
  /// - [completedAt] = latest `lastModified` timestamp when the series is
  ///                   considered completed (all episodes fully watched or
  ///                   all known episodes watched)
  ///
  /// These are derived, not raw source fields. They represent the first and
  /// last recorded watch events for the series.
  static MediaListEntry historyToListEntry({
    required String seriesId,
    required String? seriesTitle,
    required List<CrunchyrollHistoryItem> episodes,
    int? totalEpisodeCount,
  }) {
    if (episodes.isEmpty) {
      return MediaListEntry(
        providerId: _provider,
        providerMediaId: seriesId,
        status: MediaListStatus.planning,
        title: seriesTitle,
      );
    }

    final timestamps =
        episodes.map((e) => e.lastModified).whereType<DateTime>().toList()
          ..sort();

    final startedAt = timestamps.isNotEmpty ? timestamps.first : null;
    final lastWatched = timestamps.isNotEmpty ? timestamps.last : null;

    final fullyWatchedCount = episodes.where((e) => e.fullyWatched).length;
    final knownTotal = totalEpisodeCount ?? episodes.length;
    final isCompleted = fullyWatchedCount >= knownTotal && knownTotal > 0;

    return MediaListEntry(
      providerId: _provider,
      providerMediaId: seriesId,
      status: isCompleted
          ? MediaListStatus.completed
          : MediaListStatus.watching,
      episodesWatched: fullyWatchedCount,
      title: seriesTitle,
      posterUrl: _findBestPoster(episodes),
      startedAt: startedAt,
      completedAt: isCompleted ? lastWatched : null,
    );
  }

  static String? _findBestPoster(List<CrunchyrollHistoryItem> episodes) {
    for (final ep in episodes) {
      if (ep.seriesPoster != null) return ep.seriesPoster;
    }
    return null;
  }

  // ── WatchProgressEntry from history item ───────────────────────────────────

  static WatchProgressEntry? historyItemToProgressEntry(
    CrunchyrollHistoryItem item,
  ) {
    final seriesId = item.seriesId;
    if (seriesId == null) return null;
    return WatchProgressEntry(
      providerId: _provider,
      providerMediaId: seriesId,
      episodesWatched: item.fullyWatched ? 1 : 0,
      updatedAt: item.lastModified,
    );
  }

  // ── WatchProgress from history item ───────────────────────────────────────

  static WatchProgress? historyItemToWatchProgress(
    CrunchyrollHistoryItem item,
  ) {
    final episodeId = item.episodeId ?? item.id;
    final seriesId = item.seriesId;
    if (seriesId == null) return null;

    final state = item.fullyWatched
        ? WatchCompletionState.completed
        : (item.playheadSeconds != null && item.playheadSeconds! > 0
              ? WatchCompletionState.inProgress
              : WatchCompletionState.notStarted);

    return WatchProgress(
      mediaId: 'crunchyroll:$seriesId',
      episodeId: 'crunchyroll:$episodeId',
      positionSeconds: item.playheadSeconds ?? 0,
      durationSeconds: item.durationSeconds,
      completionState: state,
      lastWatchedAt: item.lastModified ?? DateTime.now().toUtc(),
      episodeNumber: item.episodeNumber != null
          ? num.tryParse(item.episodeNumber!)
          : null,
      episodeTitle: item.episodeTitle,
      thumbnailUrl: item.thumbnail,
    );
  }

  // ── MediaListEntry from watchlist item ─────────────────────────────────────

  static MediaListEntry watchlistItemToListEntry(
    CrunchyrollWatchlistItem item,
  ) {
    final seriesId = item.seriesId ?? item.id;
    return MediaListEntry(
      providerId: _provider,
      providerMediaId: seriesId,
      status: MediaListStatus.planning,
      title: item.title,
      posterUrl: item.thumbnail,
    );
  }

  // ── CrunchyList ────────────────────────────────────────────────────────────

  static CrunchyList toCrunchyList(
    CrunchyrollListSummary summary,
    List<CrunchyrollListItemDto> itemDtos,
  ) {
    return CrunchyList(
      id: summary.listId,
      title: summary.title,
      modifiedAt: summary.modifiedAt,
      total: summary.total,
      items: itemDtos
          .map(
            (dto) => CrunchyListItem(
              seriesId: dto.seriesId ?? dto.listItemId,
              title: dto.title,
              thumbnail: dto.thumbnail,
              listOrder: dto.listOrder,
            ),
          )
          .toList(),
    );
  }

  // ── Aggregate history by series ────────────────────────────────────────────

  /// Groups a flat list of history items by series ID, preserving insertion
  /// order of first encounter (most-recent first, as returned by the API).
  static Map<String, List<CrunchyrollHistoryItem>> groupHistoryBySeries(
    List<CrunchyrollHistoryItem> items,
  ) {
    final map = <String, List<CrunchyrollHistoryItem>>{};
    for (final item in items) {
      final sid = item.seriesId;
      if (sid == null) continue;
      map.putIfAbsent(sid, () => []).add(item);
    }
    return map;
  }

  // CMS Mapping

  static Media toMedia(
    CrunchyrollSeriesDto series,
    List<CrunchyrollSeasonDto> seasons,
  ) {
    return Media(
      id: 'crunchyroll:${series.id}',
      title: series.title,
      description: series.description,
      artworks: _extractArtworks(series.images),
      providerIds: [toProviderId(series.id)],
      seasons: seasons
          .where((s) {
            final lowerTitle = s.title?.toLowerCase() ?? '';
            return !lowerTitle.contains(' dub)') &&
                !lowerTitle.contains('(dub)') &&
                !lowerTitle.endsWith(' dub');
          })
          .map(
            (s) => Season(
              id: 'crunchyroll:${s.id}',
              mediaId: 'crunchyroll:${series.id}',
              seasonNumber: s.seasonNumber,
              title: s.title,
              episodeCount: s.numberOfEpisodes,
              providerIds: [
                ProviderId(
                  provider: _provider,
                  id: s.id,
                  url: 'https://www.crunchyroll.com/series/${series.id}',
                ),
              ],
            ),
          )
          .toList(),
      totalEpisodeCount: seasons.fold<int>(
        0,
        (sum, s) => sum + (s.numberOfEpisodes ?? 0),
      ),
      status: null, // Hard to infer status reliably from Crunchyroll Series DTO
    );
  }

  static List<Episode> toEpisodes(
    List<CrunchyrollEpisodeDto> dtos, {
    String? fallbackSeasonId,
  }) {
    return dtos.map((dto) {
      final thumb = _extractEpisodeThumbnail(dto.images);
      String sId = fallbackSeasonId ?? dto.seasonId;
      return Episode(
        id: 'crunchyroll:${dto.id}',
        mediaId: 'crunchyroll:${dto.seriesId}',
        seasonId: 'crunchyroll:$sId',
        episodeNumber: dto.episodeNumber,
        title: dto.title,
        description: dto.description,
        thumbnail: thumb,
        durationSeconds: dto.durationSeconds,
        airDate: dto.airDate,
        providerIds: [
          ProviderId(
            provider: _provider,
            id: dto.id,
            url: 'https://www.crunchyroll.com/watch/${dto.id}',
          ),
        ],
      );
    }).toList();
  }

  static Artwork? _extractEpisodeThumbnail(Map<String, dynamic>? images) {
    if (images == null) return null;
    final list = images['thumbnail'] as List<dynamic>?;
    if (list == null || list.isEmpty) return null;
    final variants = list.first;
    if (variants is! List || variants.isEmpty) return null;
    Map<String, dynamic>? best;
    int maxWidth = 0;
    for (final v in variants) {
      if (v is Map<String, dynamic>) {
        final w = v['width'] as int? ?? 0;
        if (w > maxWidth) {
          maxWidth = w;
          best = v;
        }
      }
    }
    if (best != null && best['source'] is String) {
      return Artwork(
        source: best['source'] as String,
        type: ArtworkType.thumbnail,
        width: best['width'] as int?,
        height: best['height'] as int?,
        providerHint: 'crunchyroll',
      );
    }
    return null;
  }

  static List<Artwork> _extractArtworks(Map<String, dynamic>? images) {
    if (images == null) return [];
    final artworks = <Artwork>[];

    void extract(String key, ArtworkType type) {
      final list = images[key] as List<dynamic>?;
      if (list != null && list.isNotEmpty) {
        final variants = list.first;
        if (variants is List && variants.isNotEmpty) {
          // Find the largest one
          Map<String, dynamic>? best;
          int maxWidth = 0;
          for (final variant in variants) {
            if (variant is Map<String, dynamic>) {
              final w = variant['width'] as int? ?? 0;
              if (w > maxWidth) {
                maxWidth = w;
                best = variant;
              }
            }
          }
          if (best != null && best['source'] is String) {
            artworks.add(
              Artwork(
                source: best['source'] as String,
                type: type,
                width: best['width'] as int?,
                height: best['height'] as int?,
                providerHint: 'crunchyroll',
              ),
            );
          }
        }
      }
    }

    extract('poster_tall', ArtworkType.poster);
    extract('poster_wide', ArtworkType.banner);
    extract('thumbnail', ArtworkType.thumbnail);

    return artworks;
  }
}
