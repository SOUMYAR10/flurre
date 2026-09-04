import '../../../domain/artwork.dart';
import '../../../domain/episode.dart';
import '../../../domain/media.dart';
import '../../../domain/media_provenance.dart';
import '../../../domain/provider_id.dart';
import '../../../domain/rating_info.dart';
import 'anidb_models.dart';

class AniDbMapper {
  static const String providerId = 'anidb';
  static const String _imageBaseUrl = 'https://cdn.anidb.net/images/main/';

  static Media toMedia(AniDbAnime anime) {
    String? mainTitle;
    final alternateTitles = <String>[];

    for (final title in anime.titles) {
      if (title.type == 'main') {
        mainTitle = title.text;
      } else {
        alternateTitles.add(title.text);
      }
    }

    if (mainTitle == null && alternateTitles.isNotEmpty) {
      mainTitle = alternateTitles.first;
    }

    final artworks = <Artwork>[];
    if (anime.picture != null && anime.picture!.isNotEmpty) {
      artworks.add(
        Artwork(
          type: ArtworkType.poster,
          source: '$_imageBaseUrl${anime.picture}',
          providerHint: providerId,
        ),
      );
    }

    RatingInfo? ratingInfo;
    if (anime.rating != null) {
      ratingInfo = RatingInfo(
        value: anime.rating!,
        scale: 10.0,
        source: providerId,
      );
    }

    MediaStatus? status;
    if (anime.endDate != null && anime.endDate!.isNotEmpty) {
      status = MediaStatus.completed;
    } else if (anime.startDate != null && anime.startDate!.isNotEmpty) {
      status = MediaStatus.ongoing;
    }

    int? releaseYear;
    if (anime.startDate != null && anime.startDate!.length >= 4) {
      releaseYear = int.tryParse(anime.startDate!.substring(0, 4));
    }

    return Media(
      id: 'anidb:${anime.id}',
      title: mainTitle ?? 'Unknown Title',
      alternateTitles: alternateTitles,
      description: anime.description,
      artworks: artworks,
      genres: const [], // AniDB categories are not easily mapped from basic HTTP API without parsing large trees.
      releaseYear: releaseYear,
      status: status,
      rating: ratingInfo,
      totalEpisodeCount: anime.episodeCount,
      providerIds: [
        ProviderId(
          provider: providerId,
          id: anime.id.toString(),
          url: 'https://anidb.net/anime/${anime.id}',
        ),
      ],
      provenance: const MediaProvenance(
        titleSource: providerId,
        artworkSource: providerId,
        descriptionSource: providerId,
        ratingSource: providerId,
      ),
    );
  }

  static List<Episode> toEpisodes(String mediaId, List<AniDbEpisode> episodes) {
    final result = <Episode>[];

    for (final ep in episodes) {
      // Epno: 1, 2, C1, S1, etc.
      // We only care about regular episodes (type="1").
      if (ep.type != '1') continue;

      final epNo = int.tryParse(ep.epNo ?? '');
      if (epNo == null) continue;

      String? mainTitle;
      for (final title in ep.titles) {
        if (title.lang == 'en') {
          mainTitle = title.text;
          break;
        }
      }
      if (mainTitle == null && ep.titles.isNotEmpty) {
        mainTitle = ep.titles.first.text;
      }

      DateTime? airDate;
      if (ep.airDate != null) {
        airDate = DateTime.tryParse(ep.airDate!);
      }

      int? durationSeconds;
      if (ep.length != null) {
        durationSeconds = ep.length! * 60; // AniDB length is usually in minutes
      }

      result.add(
        Episode(
          id: 'anidb_ep:${ep.id}',
          mediaId: mediaId,
          episodeNumber: epNo,
          title: mainTitle,
          durationSeconds: durationSeconds,
          airDate: airDate,
          providerIds: [ProviderId(provider: providerId, id: ep.id.toString())],
        ),
      );
    }

    result.sort((a, b) => a.episodeNumber.compareTo(b.episodeNumber));
    return result;
  }
}
