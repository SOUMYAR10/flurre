import 'package:dio/dio.dart';

import '../../../../../core/error/app_error.dart';
import 'tenrai_models.dart';

abstract class TenraiExecutor {
  Future<Map<String, dynamic>> execute(
    String path, {
    Map<String, dynamic>? queryParameters,
  });
}

class DioTenraiExecutor implements TenraiExecutor {
  static const String _endpoint = 'https://api.tenrai.org/v1';

  DioTenraiExecutor(this._dio);

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> execute(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        '$_endpoint$path',
        queryParameters: queryParameters,
        options: Options(validateStatus: (_) => true),
      );

      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw const NetworkError('Tenrai returned an invalid response.');
      }

      if (response.statusCode != null && response.statusCode! >= 400) {
        if (response.statusCode == 404) {
          return const {};
        }
        if (response.statusCode == 403 || response.statusCode == 429) {
          throw const NetworkError('Tenrai rate limited or forbidden.');
        }
        final message = body['message'] as String? ?? 'Tenrai API error.';
        throw NetworkError('Tenrai: $message');
      }

      return body;
    } on DioException catch (e) {
      throw NetworkError('Tenrai network error: ${e.message ?? e.type.name}');
    } on AppError {
      rethrow;
    } catch (e) {
      throw UnknownError('Tenrai unexpected error: $e');
    }
  }
}

class TenraiClient {
  TenraiClient(this._executor);

  final TenraiExecutor _executor;

  Future<List<TenraiAnime>> searchAnime(String query, {int limit = 20}) async {
    final data = await _executor.execute(
      '/anime',
      queryParameters: {'q': query, 'limit': limit},
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return TenraiPagedResponse<TenraiAnime>.fromJson(
      data,
      TenraiAnime.fromJson,
    ).data;
  }

  Future<TenraiAnime?> getAnime(int id) async {
    final data = await _executor.execute('/anime/$id');
    if (data.isEmpty || data['data'] == null) return null;
    return TenraiSingleResponse<TenraiAnime>.fromJson(
      data,
      TenraiAnime.fromJson,
    ).data;
  }

  Future<List<TenraiAnime>> getTopAnime({int limit = 20}) async {
    final data = await _executor.execute(
      '/top/anime',
      queryParameters: {'limit': limit},
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return TenraiPagedResponse<TenraiAnime>.fromJson(
      data,
      TenraiAnime.fromJson,
    ).data;
  }

  Future<List<TenraiAnime>> getSeasonalAnime({int limit = 20}) async {
    final data = await _executor.execute(
      '/seasons/now',
      queryParameters: {'limit': limit},
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return TenraiPagedResponse<TenraiAnime>.fromJson(
      data,
      TenraiAnime.fromJson,
    ).data;
  }

  Future<List<TenraiEpisode>> getEpisodes(int id, {int page = 1}) async {
    final data = await _executor.execute(
      '/anime/$id/episodes',
      queryParameters: {'page': page},
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return TenraiPagedResponse<TenraiEpisode>.fromJson(
      data,
      TenraiEpisode.fromJson,
    ).data;
  }

  Future<TenraiPagedResponse<TenraiEpisode>?> getEpisodesPaged(
    int id, {
    int page = 1,
  }) async {
    final data = await _executor.execute(
      '/anime/$id/episodes',
      queryParameters: {'page': page},
    );
    if (data.isEmpty || data['data'] == null) return null;
    return TenraiPagedResponse<TenraiEpisode>.fromJson(
      data,
      TenraiEpisode.fromJson,
    );
  }
}
