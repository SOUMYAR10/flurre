import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/data/providers/tenrai/tenrai_client.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTenraiExecutor implements TenraiExecutor {
  Map<String, dynamic> response = {};
  Object? error;
  String? lastPath;
  Map<String, dynamic>? lastQueryParameters;

  @override
  Future<Map<String, dynamic>> execute(String path, {Map<String, dynamic>? queryParameters}) async {
    lastPath = path;
    lastQueryParameters = queryParameters;
    if (error != null) throw error!;
    return response;
  }
}

void main() {
  late FakeTenraiExecutor executor;
  late TenraiClient client;

  setUp(() {
    executor = FakeTenraiExecutor();
    client = TenraiClient(executor);
  });

  group('TenraiClient', () {
    test('searchAnime returns list of TenraiAnime on success', () async {
      executor.response = {
        'pagination': {'last_visible_page': 1, 'has_next_page': false},
        'data': [
          {
            'mal_id': 1,
            'title': 'Test Anime',
          }
        ]
      };

      final result = await client.searchAnime('Test');
      expect(result.length, 1);
      expect(result.first.malId, 1);
      expect(result.first.title, 'Test Anime');
    });

    test('searchAnime returns empty list on empty response', () async {
      executor.response = {
        'pagination': {'last_visible_page': 1, 'has_next_page': false},
        'data': []
      };
      final result = await client.searchAnime('Test');
      expect(result, isEmpty);
    });

    test('getAnime returns TenraiAnime when found', () async {
      executor.response = {
        'data': {
          'mal_id': 1,
          'title': 'Test Anime',
        }
      };

      final result = await client.getAnime(1);
      expect(result, isNotNull);
      expect(result!.malId, 1);
      expect(result.title, 'Test Anime');
    });

    test('getAnime returns null when not found', () async {
      executor.response = {};
      final result = await client.getAnime(1);
      expect(result, isNull);
    });

    test('throws error on network failure', () async {
      executor.error = const NetworkError('Network failed');
      expect(() => client.searchAnime('Test'), throwsA(isA<NetworkError>()));
    });
  });
}
