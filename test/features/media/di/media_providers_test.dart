import 'package:drift/native.dart';
import 'package:flurre/data/database/app_database.dart';
import 'package:flurre/data/di/database_providers.dart';
import 'package:flurre/features/media/data/providers/anilist/anilist_client.dart';
import 'package:flurre/features/media/data/providers/mal/mal_client.dart';
import 'package:flurre/features/media/di/media_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/features/media/data/providers/tenrai/tenrai_client.dart';
import 'package:flurre/features/media/domain/services/provider_registry.dart';

class FakeTenraiExecutor implements TenraiExecutor {
  Map<String, dynamic> response = {};
  Object? error;

  @override
  Future<Map<String, dynamic>> execute(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (error != null) throw error!;
    return response;
  }
}

class FakeAnilistExecutor implements AnilistExecutor {
  Map<String, dynamic> response = {};
  Object? error;

  @override
  Future<Map<String, dynamic>> execute(
    String query, {
    Map<String, dynamic>? variables,
    String? token,
  }) async {
    if (error != null) throw error!;
    return response;
  }
}

class FakeMalExecutor implements MalExecutor {
  Map<String, dynamic> response = {};
  Object? error;

  @override
  Future<Map<String, dynamic>> execute(
    String path, {
    Map<String, dynamic>? queryParameters,
    String method = 'GET',
    dynamic data,
  }) async {
    if (error != null) throw error!;
    return response;
  }
}

void main() {
  group('Media Providers DI, Orchestration, Cache', () {
    late FakeAnilistExecutor anilistExecutor;
    late FakeMalExecutor malExecutor;
    late FakeTenraiExecutor tenraiExecutor;
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      anilistExecutor = FakeAnilistExecutor();
      malExecutor = FakeMalExecutor();
      tenraiExecutor = FakeTenraiExecutor();
      db = AppDatabase.forTesting(NativeDatabase.memory());

      container = ProviderContainer(
        overrides: [
          anilistClientProvider.overrideWithValue(
            AnilistClient(anilistExecutor),
          ),
          malClientProvider.overrideWithValue(MalClient(malExecutor)),
          tenraiClientProvider.overrideWithValue(TenraiClient(tenraiExecutor)),
          appDatabaseProvider.overrideWithValue(db),
          providerRegistryProvider.overrideWith((ref) {
            final registry = ProviderRegistry();
            registry.registerMetadataProvider(
              ref.watch(anilistProviderInstanceProvider),
            );
            registry.registerMetadataProvider(
              ref.watch(malProviderInstanceProvider),
            );
            registry.registerMetadataProvider(
              ref.watch(tenraiProviderInstanceProvider),
            );
            return registry;
          }),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('Registry contains AniList, MAL, and Tenrai', () {
      final registry = container.read(providerRegistryProvider);

      final providers = registry.metadataProviders;
      expect(providers.length, 3);
      expect(providers.any((p) => p.identity.providerId == 'anilist'), isTrue);
      expect(providers.any((p) => p.identity.providerId == 'mal'), isTrue);
      expect(providers.any((p) => p.identity.providerId == 'tenrai'), isTrue);
    });

    test('Orchestrator handles multi-provider search', () async {
      anilistExecutor.response = {
        'Page': {
          'media': [
            {
              'id': 1,
              'title': {'romaji': 'AniList Anime'},
            },
          ],
        },
      };

      malExecutor.response = {
        'data': [
          {
            'node': {'id': 2, 'title': 'MAL Anime'},
          },
        ],
      };

      tenraiExecutor.response = {
        'pagination': {'last_visible_page': 1, 'has_next_page': false},
        'data': [
          {'mal_id': 3, 'title': 'Tenrai Anime'},
        ],
      };

      final orchestrator = container.read(metadataSearchOrchestratorProvider);
      final searchResult = await orchestrator.search('query');

      expect(searchResult.allMedia.length, 3);
      expect(
        searchResult.allMedia.any((m) => m.title == 'AniList Anime'),
        isTrue,
      );
      expect(searchResult.allMedia.any((m) => m.title == 'MAL Anime'), isTrue);
      expect(
        searchResult.allMedia.any((m) => m.title == 'Tenrai Anime'),
        isTrue,
      );
      expect(searchResult.failures, isEmpty);
    });

    test('MAL failure does not destroy AniList results', () async {
      anilistExecutor.response = {
        'Page': {
          'media': [
            {
              'id': 1,
              'title': {'romaji': 'AniList Anime'},
            },
          ],
        },
      };

      malExecutor.error = Exception('MAL API failure');

      tenraiExecutor.response = {
        'pagination': {'last_visible_page': 1, 'has_next_page': false},
        'data': [
          {'mal_id': 3, 'title': 'Tenrai Anime'},
        ],
      };

      final orchestrator = container.read(metadataSearchOrchestratorProvider);
      final searchResult = await orchestrator.search('query');

      expect(searchResult.allMedia.length, 2);
      expect(
        searchResult.allMedia.any((m) => m.title == 'AniList Anime'),
        isTrue,
      );
      expect(searchResult.failures.length, 1);
      expect(searchResult.failures.first.provider.providerId, 'mal');
    });

    test('Both providers failing returns errors', () async {
      anilistExecutor.error = Exception('AniList failed');
      malExecutor.error = Exception('MAL failed');
      tenraiExecutor.error = Exception('Tenrai failed');

      final orchestrator = container.read(metadataSearchOrchestratorProvider);
      final searchResult = await orchestrator.search('query');

      expect(searchResult.allMedia, isEmpty);
      expect(searchResult.failures.length, 3);
    });

    test('MAL metadata can be persisted through MetadataRepository', () async {
      malExecutor.response = {'id': 99, 'title': 'Persistent MAL Anime'};

      final repository = container.read(metadataRepositoryProvider);

      final media = await repository.getMedia('mal', '99');
      expect(media, isNotNull);
      expect(media!.id, 'mal:99');
      expect(media.title, 'Persistent MAL Anime');

      final cachedMedia = await repository.getMedia('mal', '99');
      expect(cachedMedia, isNotNull);
      expect(cachedMedia!.id, 'mal:99');
    });

    test('MAL and AniList IDs do not collide', () async {
      anilistExecutor.response = {
        'Media': {
          'id': 123,
          'title': {'romaji': 'Collision AniList'},
        },
      };

      malExecutor.response = {'id': 123, 'title': 'Collision MAL'};

      final repository = container.read(metadataRepositoryProvider);

      final anilistMedia = await repository.getMedia('anilist', '123');
      expect(anilistMedia, isNotNull);
      expect(anilistMedia!.id, 'anilist:123');
      expect(anilistMedia.title, 'Collision AniList');

      final malMedia = await repository.getMedia('mal', '123');
      expect(malMedia, isNotNull);
      expect(malMedia!.id, 'mal:123');
      expect(malMedia.title, 'Collision MAL');
    });
  });
}
