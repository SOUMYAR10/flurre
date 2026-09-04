import '../../../../../features/media/domain/artwork.dart';
import '../../../../../features/media/domain/episode.dart';
import '../../../../../features/media/domain/media.dart';
import '../../../../../features/media/domain/media_provenance.dart';
import '../../../../../features/media/domain/provider_id.dart';
import '../../../../../features/media/domain/rating_info.dart';
import 'anilist_models.dart';

/// Converts AniList DTO objects into Flurre domain models.
///
/// No network calls, no Flutter imports, no Riverpod — pure Dart.
abstract final class AnilistMapper {
  static const String _providerId = 'anilist';

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Maps an [AnilistMedia] DTO to a Flurre [Media] domain object.
  static Media toMedia(AnilistMedia dto) {
    return Media(
      id: 'anilist:${dto.id}',
      title: _canonicalTitle(dto.title),
      alternateTitles: _alternateTitles(dto.title, dto.synonyms),
      description: _cleanDescription(dto.description),
      artworks: _artworks(dto),
      genres: List.unmodifiable(dto.genres),
      releaseYear: dto.seasonYear,
      status: _mapStatus(dto.status),
      rating: _mapRating(dto.averageScore),
      totalEpisodeCount: dto.episodes,
      providerIds: [
        ProviderId(
          provider: _providerId,
          id: dto.id.toString(),
          url: 'https://anilist.co/anime/${dto.id}',
        ),
      ],
      provenance: const MediaProvenance(
        titleSource: _providerId,
        artworkSource: _providerId,
        descriptionSource: _providerId,
        ratingSource: _providerId,
        episodeMetadataSource: _providerId,
      ),
    );
  }

  /// Builds [Episode] objects from an [AnilistMedia] DTO.
  ///
  /// If the DTO has an airing schedule covering the start of the series,
  /// air dates are preserved. If only an episode count is known, bare
  /// episodes are generated. Returns an empty list when neither is available.
  static List<Episode> toEpisodes(AnilistMedia dto) {
    final mediaId = 'anilist:${dto.id}';
    final scheduleNodes = dto.airingSchedule?.nodes ?? [];

    // Prefer airing schedule — it contains real air dates — but only when it
    // covers the series start. AniList reliably provides schedules mainly for
    // recently-aired media and truncates them to the most recent ~25 nodes,
    // so a tail-only schedule (e.g. episodes 1123–1147 of a long-running
    // series) would produce a misleading partial episode list.
    // ponytail: single-request schedule only; page through airingSchedule
    // if full air-date history for long-runners ever matters.
    final minEpisode = scheduleNodes.isEmpty
        ? null
        : scheduleNodes.map((n) => n.episode).reduce((a, b) => a < b ? a : b);
    if (minEpisode != null && minEpisode <= 1) {
      return scheduleNodes.map((node) {
        final airDate = DateTime.fromMillisecondsSinceEpoch(
          node.airingAt * 1000,
          isUtc: true,
        );
        return Episode(
          id: 'anilist:${dto.id}:ep${node.episode}',
          mediaId: mediaId,
          episodeNumber: node.episode,
          airDate: airDate,
          providerIds: [
            ProviderId(provider: _providerId, id: dto.id.toString()),
          ],
        );
      }).toList()..sort((a, b) => a.episodeNumber.compareTo(b.episodeNumber));
    }

    // Fall back to episode count only.
    final count = dto.episodes;
    if (count != null && count > 0) {
      return List.generate(
        count,
        (i) => Episode(
          id: 'anilist:${dto.id}:ep${i + 1}',
          mediaId: mediaId,
          episodeNumber: i + 1,
          providerIds: [
            ProviderId(provider: _providerId, id: dto.id.toString()),
          ],
        ),
      );
    }

    return const [];
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  /// Picks the best available title: English → Romaji → Native.
  static String _canonicalTitle(AnilistTitle title) {
    return (title.english?.isNotEmpty == true ? title.english : null) ??
        (title.romaji?.isNotEmpty == true ? title.romaji : null) ??
        title.native ??
        '';
  }

  /// Collects non-canonical titles without duplicating the canonical one.
  static List<String> _alternateTitles(
    AnilistTitle title,
    List<String> synonyms,
  ) {
    final canonical = _canonicalTitle(title);
    final candidates = [title.romaji, title.english, title.native, ...synonyms];
    return candidates
        .whereType<String>()
        .where((t) => t.isNotEmpty && t != canonical)
        .toSet()
        .toList();
  }

  /// Strips HTML tags that AniList sometimes includes even with asHtml: false.
  static String? _cleanDescription(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return raw
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .trim();
  }

  /// Builds [Artwork] list from cover image and banner.
  static List<Artwork> _artworks(AnilistMedia dto) {
    final artworks = <Artwork>[];

    final posterUrl = dto.coverImage?.extraLarge ?? dto.coverImage?.large;
    if (posterUrl != null && posterUrl.isNotEmpty) {
      artworks.add(
        Artwork(
          type: ArtworkType.poster,
          source: posterUrl,
          providerHint: _providerId,
        ),
      );
    }

    final bannerUrl = dto.bannerImage;
    if (bannerUrl != null && bannerUrl.isNotEmpty) {
      artworks.add(
        Artwork(
          type: ArtworkType.banner,
          source: bannerUrl,
          providerHint: _providerId,
        ),
      );
    }

    return artworks;
  }

  /// Maps AniList status strings to [MediaStatus].
  static MediaStatus _mapStatus(String? status) {
    switch (status) {
      case 'FINISHED':
        return MediaStatus.completed;
      case 'RELEASING':
        return MediaStatus.ongoing;
      case 'NOT_YET_RELEASED':
        return MediaStatus.upcoming;
      case 'CANCELLED':
        return MediaStatus.cancelled;
      case 'HIATUS':
        return MediaStatus.hiatus;
      default:
        return MediaStatus.unknown;
    }
  }

  /// Creates [RatingInfo] from AniList's 0–100 averageScore.
  ///
  /// Returns null when [score] is null (no votes yet).
  static RatingInfo? _mapRating(int? score) {
    if (score == null) return null;
    return RatingInfo(
      value: score.toDouble(),
      scale: 100.0,
      source: _providerId,
    );
  }
}
