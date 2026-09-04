import 'package:flutter_test/flutter_test.dart';
import 'package:flurre/features/media/data/providers/anidb/anidb_client.dart';
import 'package:flurre/features/media/data/providers/anidb/anidb_models.dart';
import 'package:flurre/features/media/data/providers/anidb/anidb_provider.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'anidb_provider_test.mocks.dart';

@GenerateMocks([AniDbClient])
void main() {
  late MockAniDbClient mockClient;
  late AniDbProvider provider;

  setUp(() {
    mockClient = MockAniDbClient();
    provider = AniDbProvider(mockClient);
  });

  group('AniDbProvider - Identity', () {
    test('declares expected capabilities', () {
      final identity = provider.identity;
      expect(identity.providerId, 'anidb');
      expect(identity.displayName, 'AniDB');
      expect(identity.capabilities, {
        ProviderCapability.metadata,
        ProviderCapability.episodes,
        ProviderCapability.artwork,
      });
      expect(
        identity.capabilities.contains(ProviderCapability.search),
        isFalse,
      );
      expect(
        identity.capabilities.contains(ProviderCapability.recommendations),
        isFalse,
      );
    });
  });

  group('AniDbProvider - search', () {
    test(
      'returns empty list as search is not supported via HTTP API',
      () async {
        final result = await provider.search('test');
        expect(result, isEmpty);
      },
    );
  });

  group('AniDbProvider - getMedia', () {
    test('returns null when id is invalid', () async {
      expect(await provider.getMedia('invalid'), isNull);
    });

    test('returns null when client returns null', () async {
      when(mockClient.getAnime(1)).thenAnswer((_) async => null);
      expect(await provider.getMedia('1'), isNull);
    });

    test('maps Anime to Media', () async {
      when(mockClient.getAnime(1)).thenAnswer(
        (_) async => const AniDbAnime(
          id: 1,
          titles: [AniDbTitle(type: 'main', lang: 'en', text: 'Test')],
          episodes: [],
        ),
      );

      final media = await provider.getMedia('1');
      expect(media, isNotNull);
      expect(media!.id, 'anidb:1');
      expect(media.title, 'Test');
    });
  });

  group('AniDbProvider - getEpisodes', () {
    test('returns empty when id is invalid', () async {
      expect(await provider.getEpisodes('invalid'), isEmpty);
    });

    test('returns empty when client returns null', () async {
      when(mockClient.getAnime(1)).thenAnswer((_) async => null);
      expect(await provider.getEpisodes('1'), isEmpty);
    });

    test('maps episodes correctly', () async {
      when(mockClient.getAnime(1)).thenAnswer(
        (_) async => const AniDbAnime(
          id: 1,
          titles: [],
          episodes: [
            AniDbEpisode(
              id: 10,
              epNo: '1',
              type: '1',
              titles: [AniDbTitle(type: 'main', lang: 'en', text: 'Ep 1')],
            ),
          ],
        ),
      );

      final episodes = await provider.getEpisodes('1');
      expect(episodes.length, 1);
      expect(episodes.first.id, 'anidb_ep:10');
      expect(episodes.first.episodeNumber, 1);
      expect(episodes.first.title, 'Ep 1');
    });
  });

  group('AniDbProvider - getEpisode', () {
    test('returns episode when found', () async {
      when(mockClient.getAnime(1)).thenAnswer(
        (_) async => const AniDbAnime(
          id: 1,
          titles: [],
          episodes: [
            AniDbEpisode(
              id: 10,
              epNo: '1',
              type: '1',
              titles: [AniDbTitle(type: 'main', lang: 'en', text: 'Ep 1')],
            ),
            AniDbEpisode(
              id: 11,
              epNo: '2',
              type: '1',
              titles: [AniDbTitle(type: 'main', lang: 'en', text: 'Ep 2')],
            ),
          ],
        ),
      );

      final ep = await provider.getEpisode('1', 2);
      expect(ep, isNotNull);
      expect(ep!.episodeNumber, 2);
    });

    test('returns null when not found', () async {
      when(mockClient.getAnime(1)).thenAnswer(
        (_) async => const AniDbAnime(id: 1, titles: [], episodes: []),
      );

      final ep = await provider.getEpisode('1', 2);
      expect(ep, isNull);
    });
  });
}
