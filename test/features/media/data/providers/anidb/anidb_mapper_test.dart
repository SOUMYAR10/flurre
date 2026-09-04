import 'package:flutter_test/flutter_test.dart';
import 'package:flurre/features/media/data/providers/anidb/anidb_mapper.dart';
import 'package:flurre/features/media/data/providers/anidb/anidb_models.dart';
import 'package:flurre/features/media/domain/artwork.dart';
import 'package:flurre/features/media/domain/media.dart';

void main() {
  group('AniDbMapper.toMedia', () {
    test('maps all fields correctly', () {
      const anime = AniDbAnime(
        id: 8076,
        type: 'TV Series',
        episodeCount: 26,
        startDate: '1998-04-03',
        endDate: '1999-04-24',
        picture: 'bebop.jpg',
        description: 'In the year 2071...',
        rating: 9.13,
        titles: [
          AniDbTitle(type: 'official', lang: 'ja', text: 'カウボーイビバップ'),
          AniDbTitle(type: 'main', lang: 'en', text: 'Cowboy Bebop'),
          AniDbTitle(type: 'synonym', lang: 'en', text: 'Cowboy Bebop!'),
        ],
        episodes: [],
      );

      final media = AniDbMapper.toMedia(anime);

      expect(media.id, 'anidb:8076');
      expect(media.title, 'Cowboy Bebop');
      expect(media.alternateTitles, ['カウボーイビバップ', 'Cowboy Bebop!']);
      expect(media.releaseYear, 1998);
      expect(media.status, MediaStatus.completed);
      expect(media.description, 'In the year 2071...');
      expect(media.totalEpisodeCount, 26);
      expect(media.rating?.value, 9.13);
      expect(media.rating?.scale, 10.0);
      expect(media.rating?.source, 'anidb');
      expect(media.artworks.length, 1);
      expect(media.artworks.first.type, ArtworkType.poster);
      expect(
        media.artworks.first.source,
        'https://cdn.anidb.net/images/main/bebop.jpg',
      );

      expect(media.providerIds.length, 1);
      expect(media.providerIds.first.provider, 'anidb');
      expect(media.providerIds.first.id, '8076');
    });

    test('handles missing optional fields', () {
      const anime = AniDbAnime(
        id: 1,
        titles: [AniDbTitle(type: 'main', lang: 'en', text: 'Test')],
        episodes: [],
      );

      final media = AniDbMapper.toMedia(anime);

      expect(media.releaseYear, isNull);
      expect(media.status, isNull);
      expect(media.rating, isNull);
      expect(media.artworks, isEmpty);
      expect(media.totalEpisodeCount, isNull);
    });

    test('ongoing status when end date missing', () {
      const anime = AniDbAnime(
        id: 1,
        startDate: '2024-01-01',
        titles: [AniDbTitle(type: 'main', lang: 'en', text: 'Test')],
        episodes: [],
      );

      final media = AniDbMapper.toMedia(anime);

      expect(media.status, MediaStatus.ongoing);
    });
  });

  group('AniDbMapper.toEpisodes', () {
    test('maps regular episodes correctly and ignores specials', () {
      const episodesDto = [
        AniDbEpisode(
          id: 1,
          epNo: '1',
          type: '1',
          length: 25,
          airDate: '1998-04-03',
          titles: [AniDbTitle(type: 'main', lang: 'en', text: 'Ep 1')],
        ),
        AniDbEpisode(
          id: 2,
          epNo: 'S1', // Special
          type: '2',
          length: 25,
          titles: [AniDbTitle(type: 'main', lang: 'en', text: 'Special 1')],
        ),
        AniDbEpisode(
          id: 3,
          epNo: '2',
          type: '1',
          length: null,
          titles: [AniDbTitle(type: 'main', lang: 'ja', text: 'Ep 2')],
        ),
      ];

      final episodes = AniDbMapper.toEpisodes('anidb:1', episodesDto);

      expect(episodes.length, 2);
      expect(episodes[0].episodeNumber, 1);
      expect(episodes[0].title, 'Ep 1');
      expect(episodes[0].durationSeconds, 25 * 60);
      expect(episodes[0].airDate?.year, 1998);

      expect(episodes[1].episodeNumber, 2);
      expect(
        episodes[1].title,
        'Ep 2',
      ); // Fallback to first title since no English title
      expect(episodes[1].durationSeconds, isNull);
    });
  });
}
