import 'package:flurre/features/media/data/providers/tenrai/tenrai_mapper.dart';
import 'package:flurre/features/media/data/providers/tenrai/tenrai_models.dart';
import 'package:flurre/features/media/domain/artwork.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TenraiMapper', () {
    test('toMedia maps correctly', () {
      final dto = TenraiAnime(
        malId: 1,
        title: 'Title',
        titleEnglish: 'Title EN',
        titleJapanese: 'Title JP',
        titleSynonyms: ['Alt'],
        images: TenraiImages(
          jpg: TenraiImageUrls(largeImageUrl: 'url1'),
          webp: TenraiImageUrls(imageUrl: 'url2'),
        ),
        synopsis: 'Desc',
        score: 8.5,
        type: 'TV',
        status: 'Currently Airing',
        episodes: 12,
        genres: [TenraiGenre(malId: 1, name: 'Action')],
      );

      final media = TenraiMapper.toMedia(dto);

      expect(media.id, 'tenrai:1');
      expect(media.title, 'Title');
      expect(
        media.alternateTitles,
        containsAll(['Title EN', 'Title JP', 'Alt']),
      );
      expect(media.description, 'Desc');
      expect(media.status, MediaStatus.ongoing);
      expect(media.totalEpisodeCount, 12);
      expect(media.genres, ['Action']);
      expect(media.rating?.value, 8.5);
      expect(media.rating?.normalizedValue, 0.85);

      expect(media.artworks.length, 2);
      expect(media.artworks.first.source, 'url1');
      expect(media.artworks.first.type, ArtworkType.poster);
    });

    test('toEpisode maps correctly', () {
      final dto = TenraiEpisode(
        malId: 2,
        title: 'Ep 2',
        titleJapanese: 'Eppu 2',
        aired: '2023-10-01T00:00:00+00:00',
        synopsis: 'Ep Desc',
        images: TenraiEpisodeImages(
          jpg: TenraiEpisodeImageUrls(imageUrl: 'thumb_url'),
        ),
      );

      final ep = TenraiMapper.toEpisode(dto, 1);

      expect(ep.id, 'tenrai:1:ep:2');
      expect(ep.mediaId, 'tenrai:1');
      expect(ep.episodeNumber, 2);
      expect(ep.title, 'Ep 2');
      expect(ep.description, 'Ep Desc');
      expect(ep.thumbnail?.source, 'thumb_url');
      expect(ep.airDate?.year, 2023);
    });
  });
}
