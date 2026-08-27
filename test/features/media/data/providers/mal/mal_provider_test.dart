import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/data/providers/mal/mal_client.dart';
import 'package:flurre/features/media/data/providers/mal/mal_provider.dart';
import 'package:flurre/features/media/domain/models/media_list_entry.dart';
import 'package:flurre/features/media/domain/models/watch_progress_entry.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeMalExecutor implements MalExecutor {
  Map<String, dynamic> response = {};
  Object? error;

  String? lastPath;
  String? lastMethod;
  Map<String, dynamic>? lastQuery;
  dynamic lastData;

  @override
  Future<Map<String, dynamic>> execute(
    String path, {
    Map<String, dynamic>? queryParameters,
    String method = 'GET',
    dynamic data,
  }) async {
    lastPath = path;
    lastMethod = method;
    lastQuery = queryParameters;
    lastData = data;
    
    if (error != null) throw error!;
    return response;
  }
}

void main() {
  late FakeMalExecutor executor;
  late MalClient client;
  late MalProvider provider;

  setUp(() {
    executor = FakeMalExecutor();
    client = MalClient(executor);
    provider = MalProvider(client);
  });

  group('MalProvider', () {
    test('identity has correct values', () {
      expect(provider.identity.providerId, 'mal');
      expect(provider.identity.displayName, 'MyAnimeList');
      expect(
        provider.identity.capabilities,
        containsAll([
          ProviderCapability.search,
          ProviderCapability.metadata,
          ProviderCapability.artwork,
          ProviderCapability.recommendations,
        ]),
      );
      expect(provider.identity.capabilities, isNot(contains(ProviderCapability.episodes)));
    });

    test('search returns mapped media', () async {
      executor.response = {
        'data': [
          {
            'node': {'id': 1, 'title': 'Test'}
          }
        ]
      };

      final results = await provider.search('query');
      expect(results.length, 1);
      expect(results.first.id, 'mal:1');
      expect(results.first.title, 'Test');
    });

    test('search returns empty when query is empty', () async {
      final results = await provider.search('   ');
      expect(results, isEmpty);
      // executor not called
    });

    test('getMedia returns mapped media', () async {
      executor.response = {
        'id': 1,
        'title': 'Test',
      };

      final result = await provider.getMedia('1');
      expect(result, isNotNull);
      expect(result!.id, 'mal:1');
      expect(result.title, 'Test');
    });

    test('getMedia returns null when not found', () async {
      executor.response = {};
      final result = await provider.getMedia('1');
      expect(result, isNull);
    });

    test('getMedia throws when providerMediaId is invalid', () async {
      expect(() => provider.getMedia('invalid'), throwsA(isA<NetworkError>()));
    });
  });

  group('MalProvider - AccountProvider', () {
    test('identity declares account capabilities', () {
      expect(
        provider.identity.capabilities,
        containsAll([
          ProviderCapability.account,
          ProviderCapability.accountRead,
          ProviderCapability.accountWrite,
          ProviderCapability.listRead,
          ProviderCapability.listWrite,
          ProviderCapability.progressRead,
          ProviderCapability.progressWrite,
        ]),
      );
    });

    test('currentUser maps MalUser to AccountUser', () async {
      executor.response = {
        'id': 1234,
        'name': 'soumy',
        'picture': 'https://example.com/pic.jpg',
      };
      
      final user = await provider.currentUser;
      expect(user, isNotNull);
      expect(user!.userId, '1234');
      expect(user.displayName, 'soumy');
      expect(user.avatarUrl, 'https://example.com/pic.jpg');
      expect(user.providerId, 'mal');
    });

    test('currentUser returns null on error or empty', () async {
      executor.response = {};
      final user = await provider.currentUser;
      expect(user, isNull);
      
      executor.error = Exception('Network fail');
      final userErr = await provider.currentUser;
      expect(userErr, isNull);
    });

    test('readWatchlist maps entries correctly', () async {
      executor.response = {
        'data': [
          {
            'node': {'id': 1, 'title': 'Test Anime'},
            'list_status': {
              'status': 'watching',
              'score': 8,
              'num_episodes_watched': 4,
              'is_rewatching': false,
            }
          }
        ]
      };

      final list = await provider.readWatchlist();
      expect(list.length, 1);
      final entry = list.first;
      expect(entry.providerMediaId, '1');
      expect(entry.status.name, 'watching');
      expect(entry.score, 8.0);
      expect(entry.episodesWatched, 4);
    });
    
    test('writeWatchlistEntry maps to correct status and updates', () async {
      executor.response = {};
      
      await provider.writeWatchlistEntry(
        const MediaListEntry(
          providerId: 'mal',
          providerMediaId: '42',
          status: MediaListStatus.watching,
          score: 9.0,
          episodesWatched: 5,
        ),
      );

      expect(executor.lastPath, '/anime/42/my_list_status');
      expect(executor.lastMethod, 'PATCH');
      expect(executor.lastData, {
        'status': 'watching',
        'score': 9,
        'num_watched_episodes': 5,
      });
    });

    test('readProgress gets correct progress', () async {
      executor.response = {
        'data': [
          {
            'node': {'id': 42, 'title': 'Test Anime'},
            'list_status': {
              'status': 'watching',
              'score': 8,
              'num_episodes_watched': 10,
            }
          }
        ]
      };

      final progress = await provider.readProgress('42');
      expect(progress, isNotNull);
      expect(progress!.providerMediaId, '42');
      expect(progress.episodesWatched, 10);
      expect(progress.score, 8.0);
    });

    test('writeProgress writes correct progress', () async {
      executor.response = {};
      
      await provider.writeProgress(
        const WatchProgressEntry(
          providerId: 'mal',
          providerMediaId: '42',
          episodesWatched: 11,
          score: 8.5,
        ),
      );

      expect(executor.lastPath, '/anime/42/my_list_status');
      expect(executor.lastMethod, 'PATCH');
      expect(executor.lastData, {
        'num_watched_episodes': 11,
        'score': 8,
      });
    });
  });
}
