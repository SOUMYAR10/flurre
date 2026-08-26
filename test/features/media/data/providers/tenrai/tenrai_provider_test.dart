import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/data/providers/tenrai/tenrai_client.dart';
import 'package:flurre/features/media/data/providers/tenrai/tenrai_models.dart';
import 'package:flurre/features/media/data/providers/tenrai/tenrai_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTenraiClient implements TenraiClient {
  List<TenraiAnime> searchResponse = [];
  TenraiAnime? animeResponse;
  List<TenraiEpisode> episodeResponse = [];
  List<TenraiAnime> topResponse = [];
  bool throwError = false;

  @override
  Future<TenraiAnime?> getAnime(int id) async {
    if (throwError) throw const NetworkError('Failed');
    return animeResponse;
  }

  @override
  Future<List<TenraiEpisode>> getEpisodes(int id, {int page = 1}) async {
    if (throwError) throw const NetworkError('Failed');
    return episodeResponse;
  }

  @override
  Future<TenraiPagedResponse<TenraiEpisode>?> getEpisodesPaged(int id, {int page = 1}) async {
    if (throwError) throw const NetworkError('Failed');
    if (episodeResponse.isEmpty) return null;
    return TenraiPagedResponse(
      pagination: TenraiPagination(lastVisiblePage: 1, hasNextPage: false),
      data: episodeResponse,
    );
  }

  @override
  Future<List<TenraiAnime>> getSeasonalAnime({int limit = 20}) async {
    if (throwError) throw const NetworkError('Failed');
    return topResponse;
  }

  @override
  Future<List<TenraiAnime>> getTopAnime({int limit = 20}) async {
    if (throwError) throw const NetworkError('Failed');
    return topResponse;
  }

  @override
  Future<List<TenraiAnime>> searchAnime(String query, {int limit = 20}) async {
    if (throwError) throw const NetworkError('Failed');
    return searchResponse;
  }
}

void main() {
  late FakeTenraiClient client;
  late TenraiProvider provider;

  setUp(() {
    client = FakeTenraiClient();
    provider = TenraiProvider(client);
  });

  group('TenraiProvider', () {
    test('identity is correct', () {
      expect(provider.identity.providerId, 'tenrai');
      expect(provider.identity.displayName, 'Tenrai');
      expect(provider.identity.capabilities.length, 5);
    });

    test('search returns mapped media', () async {
      client.searchResponse = [
        TenraiAnime(malId: 1, title: 'Title'),
      ];
      final result = await provider.search('test');
      expect(result.length, 1);
      expect(result.first.id, 'tenrai:1');
    });

    test('getMedia returns mapped media', () async {
      client.animeResponse = TenraiAnime(malId: 1, title: 'Title');
      final result = await provider.getMedia('1');
      expect(result?.id, 'tenrai:1');
    });

    test('getMedia throws NetworkError on invalid id', () async {
      expect(() => provider.getMedia('abc'), throwsA(isA<NetworkError>()));
    });

    test('getEpisodes returns mapped episodes', () async {
      client.episodeResponse = [
        TenraiEpisode(malId: 1, title: 'Ep 1'),
      ];
      final result = await provider.getEpisodes('1');
      expect(result.length, 1);
      expect(result.first.episodeNumber, 1);
    });

    test('getEpisode returns specific episode', () async {
      client.episodeResponse = [
        TenraiEpisode(malId: 1, title: 'Ep 1'),
        TenraiEpisode(malId: 2, title: 'Ep 2'),
      ];
      final result = await provider.getEpisode('1', 2);
      expect(result?.episodeNumber, 2);
    });

    test('trending and popular return correctly', () async {
      client.topResponse = [TenraiAnime(malId: 1, title: 'Top')];
      
      final trending = await provider.getTrending();
      expect(trending.length, 1);
      
      final popular = await provider.getPopular();
      expect(popular.length, 1);
    });
  });
}
