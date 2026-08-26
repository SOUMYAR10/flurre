import 'package:dio/dio.dart';

import '../../../../../core/error/app_error.dart';
import 'mal_models.dart';

abstract class MalExecutor {
  Future<Map<String, dynamic>> execute(String path, {Map<String, dynamic>? queryParameters});
}

class DioMalExecutor implements MalExecutor {
  static const String _endpoint = 'https://api.myanimelist.net/v2';

  DioMalExecutor(this._dio, this._clientId);

  final Dio _dio;
  final String _clientId;

  @override
  Future<Map<String, dynamic>> execute(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _dio.get<dynamic>(
        '$_endpoint$path',
        queryParameters: queryParameters,
        options: Options(
          headers: {
            'X-MAL-CLIENT-ID': _clientId,
          },
          validateStatus: (_) => true,
        ),
      );

      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw const NetworkError('MAL returned an invalid response.');
      }

      if (response.statusCode != null && response.statusCode! >= 400) {
        if (response.statusCode == 404) {
          return const {};
        }
        if (response.statusCode == 403 || response.statusCode == 429) {
          throw const NetworkError('MAL rate limited or forbidden.');
        }
        final message = body['message'] as String? ?? 'MAL API error.';
        throw NetworkError('MAL: $message');
      }

      return body;
    } on DioException catch (e) {
      throw NetworkError('MAL network error: ${e.message ?? e.type.name}');
    } on AppError {
      rethrow;
    } catch (e) {
      throw UnknownError('MAL unexpected error: $e');
    }
  }
}

class MalClient {
  MalClient(this._executor);

  final MalExecutor _executor;

  static const _fields = 'id,title,main_picture,alternative_titles,synopsis,mean,media_type,status,genres,num_episodes,start_season,average_episode_duration,pictures';

  Future<List<MalAnime>> searchAnime(String query, {int limit = 20}) async {
    final data = await _executor.execute(
      '/anime',
      queryParameters: {'q': query, 'limit': limit, 'fields': _fields},
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return MalPagedResponse<MalAnime>.fromJson(data, MalAnime.fromJson)
        .data
        .map((n) => n.node)
        .toList();
  }

  Future<MalAnime?> getAnime(int id) async {
    final data = await _executor.execute(
      '/anime/$id',
      queryParameters: {'fields': _fields},
    );
    if (data.isEmpty) return null;
    return MalAnime.fromJson(data);
  }

  Future<List<MalAnime>> getRanking(String rankingType, {int limit = 20}) async {
    final data = await _executor.execute(
      '/anime/ranking',
      queryParameters: {'ranking_type': rankingType, 'limit': limit, 'fields': _fields},
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return MalPagedResponse<MalAnime>.fromJson(data, MalAnime.fromJson)
        .data
        .map((n) => n.node)
        .toList();
  }

  Future<List<MalAnime>> getSeasonal(int year, String season, {int limit = 20}) async {
    final data = await _executor.execute(
      '/anime/season/$year/$season',
      queryParameters: {'limit': limit, 'fields': _fields},
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return MalPagedResponse<MalAnime>.fromJson(data, MalAnime.fromJson)
        .data
        .map((n) => n.node)
        .toList();
  }
}
