import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/data/providers/mal/mal_client.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeMalExecutor implements MalExecutor {
  Map<String, dynamic> response = {};
  Object? error;
  String? lastPath;
  Map<String, dynamic>? lastQueryParameters;

  @override
  Future<Map<String, dynamic>> execute(
    String path, {
    Map<String, dynamic>? queryParameters,
    String method = 'GET',
    dynamic data,
  }) async {
    lastPath = path;
    lastQueryParameters = queryParameters;
    if (error != null) throw error!;
    return response;
  }
}

void main() {
  late FakeMalExecutor executor;
  late MalClient client;

  setUp(() {
    executor = FakeMalExecutor();
    client = MalClient(executor);
  });

  group('MalClient', () {
    test('searchAnime returns list of MalAnime on success', () async {
      executor.response = {
        'data': [
          {
            'node': {
              'id': 1,
              'title': 'Test Anime',
            }
          }
        ]
      };

      final result = await client.searchAnime('Test');
      expect(result.length, 1);
      expect(result.first.id, 1);
      expect(result.first.title, 'Test Anime');
    });

    test('searchAnime returns empty list on empty response', () async {
      executor.response = {'data': []};
      final result = await client.searchAnime('Test');
      expect(result, isEmpty);
    });

    test('getAnime returns MalAnime when found', () async {
      executor.response = {
        'id': 1,
        'title': 'Test Anime',
      };

      final result = await client.getAnime(1);
      expect(result, isNotNull);
      expect(result!.id, 1);
      expect(result.title, 'Test Anime');
    });

    test('getAnime returns null when not found', () async {
      executor.response = {}; // DioMalExecutor returns empty map for 404
      final result = await client.getAnime(1);
      expect(result, isNull);
    });

    test('throws error on network failure', () async {
      executor.error = const NetworkError('Network failed');
      expect(() => client.searchAnime('Test'), throwsA(isA<NetworkError>()));
    });
  });
}
