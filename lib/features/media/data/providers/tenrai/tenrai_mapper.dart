import '../../../domain/artwork.dart';
import '../../../domain/episode.dart';
import '../../../domain/media.dart';
import '../../../domain/provider_id.dart';
import '../../../domain/rating_info.dart';
import 'tenrai_models.dart';

class TenraiMapper {
  static const _providerId = 'tenrai';

  static Media toMedia(TenraiAnime dto) {
    final artworks = <Artwork>[];

    if (dto.images?.jpg?.largeImageUrl != null) {
      artworks.add(
        Artwork(
          source: dto.images!.jpg!.largeImageUrl!,
          type: ArtworkType.poster,
        ),
      );
    } else if (dto.images?.jpg?.imageUrl != null) {
      artworks.add(
        Artwork(source: dto.images!.jpg!.imageUrl!, type: ArtworkType.poster),
      );
    }

    if (dto.images?.webp?.largeImageUrl != null) {
      artworks.add(
        Artwork(
          source: dto.images!.webp!.largeImageUrl!,
          type: ArtworkType.poster,
        ),
      );
    } else if (dto.images?.webp?.imageUrl != null) {
      artworks.add(
        Artwork(source: dto.images!.webp!.imageUrl!, type: ArtworkType.poster),
      );
    }

    final ratings = <RatingInfo>[];
    if (dto.score != null && dto.score! > 0) {
      ratings.add(
        RatingInfo(
          source: 'Tenrai',
          value: dto.score!,
          scale: 10.0,
          normalizedValue: dto.score! / 10.0,
        ),
      );
    }

    final ratingsVal = ratings.isNotEmpty ? ratings.first : null;

    return Media(
      id: '$_providerId:${dto.malId}',
      providerIds: [
        ProviderId(provider: _providerId, id: dto.malId.toString()),
        ProviderId(provider: 'mal', id: dto.malId.toString()),
      ],
      title:
          dto.title ?? dto.titleEnglish ?? dto.titleJapanese ?? 'Unknown Title',
      alternateTitles: [
        if (dto.titleEnglish != null && dto.titleEnglish != dto.title)
          dto.titleEnglish!,
        if (dto.titleJapanese != null && dto.titleJapanese != dto.title)
          dto.titleJapanese!,
        ...dto.titleSynonyms,
      ],
      description: dto.synopsis ?? '',
      artworks: artworks,
      rating: ratingsVal,
      status: _mapStatus(dto.status),
      genres: dto.genres.map((g) => g.name).toList(),
      totalEpisodeCount: dto.episodes,
      seasons: const [],
      releaseYear: dto.year,
    );
  }

  static Episode toEpisode(TenraiEpisode dto, int mediaMalId) {
    String? thumbnailUrl = dto.images?.jpg?.imageUrl;

    return Episode(
      id: '$_providerId:$mediaMalId:ep:${dto.malId}',
      mediaId: '$_providerId:$mediaMalId',
      providerIds: [
        ProviderId(provider: _providerId, id: dto.malId.toString()),
        ProviderId(provider: 'mal', id: dto.malId.toString()),
      ],
      episodeNumber: dto.malId,
      title: dto.title ?? dto.titleJapanese ?? 'Episode ${dto.malId}',
      description: dto.synopsis,
      thumbnail: thumbnailUrl != null
          ? Artwork(type: ArtworkType.thumbnail, source: thumbnailUrl)
          : null,
      airDate: dto.aired != null ? DateTime.tryParse(dto.aired!) : null,
      durationSeconds: null,
    );
  }

  static MediaStatus _mapStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'finished airing':
        return MediaStatus.completed;
      case 'currently airing':
        return MediaStatus.ongoing;
      case 'not yet aired':
        return MediaStatus.upcoming;
      default:
        return MediaStatus.unknown;
    }
  }
}
