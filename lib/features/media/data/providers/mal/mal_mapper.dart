import '../../../domain/artwork.dart';
import '../../../domain/media.dart';
import '../../../domain/provider_id.dart';
import '../../../domain/rating_info.dart';
import 'mal_models.dart';

class MalMapper {
  static Media toMedia(MalAnime dto) {
    return Media(
      id: 'mal:${dto.id}',
      title: dto.title,
      alternateTitles: _buildAlternateTitles(dto),
      description: dto.synopsis,
      artworks: _buildArtworks(dto),
      genres: dto.genres?.map((g) => g.name).toList() ?? const [],
      releaseYear: dto.startSeason?.year,
      status: _mapStatus(dto.status),
      rating: _buildRating(dto.mean),
      totalEpisodeCount: dto.numEpisodes,
      providerIds: [ProviderId(provider: 'mal', id: dto.id.toString())],
    );
  }

  static List<String> _buildAlternateTitles(MalAnime dto) {
    final titles = <String>{};
    if (dto.alternativeTitles?.en != null &&
        dto.alternativeTitles!.en!.isNotEmpty) {
      titles.add(dto.alternativeTitles!.en!);
    }
    if (dto.alternativeTitles?.ja != null &&
        dto.alternativeTitles!.ja!.isNotEmpty) {
      titles.add(dto.alternativeTitles!.ja!);
    }
    if (dto.alternativeTitles?.synonyms != null) {
      titles.addAll(
        dto.alternativeTitles!.synonyms!.where((s) => s.isNotEmpty),
      );
    }
    return titles.toList();
  }

  static List<Artwork> _buildArtworks(MalAnime dto) {
    final artworks = <Artwork>[];
    if (dto.mainPicture != null) {
      final source = dto.mainPicture!.large ?? dto.mainPicture!.medium;
      if (source != null && source.isNotEmpty) {
        artworks.add(
          Artwork(
            type: ArtworkType.poster,
            source: source,
            providerHint: 'mal',
          ),
        );
      }
    }
    return artworks;
  }

  static MediaStatus? _mapStatus(String? status) {
    switch (status) {
      case 'finished_airing':
        return MediaStatus.completed;
      case 'currently_airing':
        return MediaStatus.ongoing;
      case 'not_yet_aired':
        return MediaStatus.upcoming;
      default:
        return MediaStatus.unknown;
    }
  }

  static RatingInfo? _buildRating(double? mean) {
    if (mean == null) return null;
    return RatingInfo(value: mean, scale: 10.0, source: 'mal');
  }
}
