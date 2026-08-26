import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/data/providers/mal/mal_client.dart';
import 'package:flurre/features/media/data/providers/mal/mal_provider.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeMalExecutor implements MalExecutor {
  Map<String, dynamic> response = {};
  Object? error;

  @override
  Future<Map<String, dynamic>> execute(String path, {Map<String, dynamic>? queryParameters}) async {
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
}
