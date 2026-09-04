import 'package:flurre/features/media/data/providers/mal/mal_mapper.dart';
import 'package:flurre/features/media/data/providers/mal/mal_models.dart';
import 'package:flurre/features/media/domain/artwork.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MalMapper', () {
    test('maps basic fields correctly', () {
      final dto = MalAnime(
        id: 1,
        title: 'Title',
        synopsis: 'Synopsis',
        numEpisodes: 12,
        mean: 8.5,
        status: 'finished_airing',
        startSeason: MalStartSeason(year: 2023, season: 'spring'),
        genres: [MalGenre(id: 1, name: 'Action')],
      );

      final media = MalMapper.toMedia(dto);

      expect(media.id, 'mal:1');
      expect(media.title, 'Title');
      expect(media.description, 'Synopsis');
      expect(media.totalEpisodeCount, 12);
      expect(media.rating?.value, 8.5);
      expect(media.rating?.scale, 10.0);
      expect(media.status, MediaStatus.completed);
      expect(media.releaseYear, 2023);
      expect(media.genres, ['Action']);
      expect(media.providerIds.first.provider, 'mal');
      expect(media.providerIds.first.id, '1');
    });

    test('maps unknown status to unknown', () {
      final dto = MalAnime(id: 1, title: 'Title', status: 'some_new_status');

      final media = MalMapper.toMedia(dto);
      expect(media.status, MediaStatus.unknown);
    });

    test('maps alternate titles correctly', () {
      final dto = MalAnime(
        id: 1,
        title: 'Title',
        alternativeTitles: MalAlternativeTitles(
          en: 'English Title',
          ja: 'Japanese Title',
          synonyms: ['Synonym 1', 'Synonym 2'],
        ),
      );

      final media = MalMapper.toMedia(dto);
      expect(
        media.alternateTitles,
        containsAll([
          'English Title',
          'Japanese Title',
          'Synonym 1',
          'Synonym 2',
        ]),
      );
    });

    test('maps artwork correctly', () {
      final dto = MalAnime(
        id: 1,
        title: 'Title',
        mainPicture: MalPicture(large: 'large_url', medium: 'medium_url'),
      );

      final media = MalMapper.toMedia(dto);
      expect(media.artworks.length, 1);
      expect(media.artworks.first.type, ArtworkType.poster);
      expect(media.artworks.first.source, 'large_url');
      expect(media.artworks.first.providerHint, 'mal');
    });

    test('maps artwork with medium fallback', () {
      final dto = MalAnime(
        id: 1,
        title: 'Title',
        mainPicture: MalPicture(medium: 'medium_url'),
      );

      final media = MalMapper.toMedia(dto);
      expect(media.artworks.length, 1);
      expect(media.artworks.first.type, ArtworkType.poster);
      expect(media.artworks.first.source, 'medium_url');
      expect(media.artworks.first.providerHint, 'mal');
    });
  });
}
