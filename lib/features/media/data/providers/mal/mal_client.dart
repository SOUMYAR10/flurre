import 'package:dio/dio.dart';

import '../../../../../core/error/app_error.dart';
import 'mal_auth_client.dart';
import 'mal_models.dart';

abstract class MalExecutor {
  Future<Map<String, dynamic>> execute(
    String path, {
    Map<String, dynamic>? queryParameters,
    String method = 'GET',
    dynamic data,
  });
}

class DioMalExecutor implements MalExecutor {
  static const String _endpoint = 'https://api.myanimelist.net/v2';

  DioMalExecutor(this._dio, this._clientId, [this._authClient]);

  final Dio _dio;
  final String _clientId;
  final MalAuthClient? _authClient;

  @override
  Future<Map<String, dynamic>> execute(
    String path, {
    Map<String, dynamic>? queryParameters,
    String method = 'GET',
    dynamic data,
  }) async {
    try {
      return await _executeInner(
        path,
        queryParameters: queryParameters,
        method: method,
        data: data,
      );
    } on NetworkError catch (e) {
      final auth = _authClient;
      if (e.message.contains('401') && auth != null) {
        final refreshed = await auth.refresh();
        if (refreshed) {
          return await _executeInner(
            path,
            queryParameters: queryParameters,
            method: method,
            data: data,
          );
        }
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _executeInner(
    String path, {
    Map<String, dynamic>? queryParameters,
    String method = 'GET',
    dynamic data,
  }) async {
    try {
      final token = await _authClient?.getAccessToken();
      final headers = <String, dynamic>{};
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      } else {
        headers['X-MAL-CLIENT-ID'] = _clientId;
      }
      if (method == 'PATCH' || method == 'POST') {
        headers['Content-Type'] = 'application/x-www-form-urlencoded';
      }

      final response = await _dio.request<dynamic>(
        '$_endpoint$path',
        queryParameters: queryParameters,
        data: data,
        options: Options(
          method: method,
          headers: headers,
          validateStatus: (_) => true,
        ),
      );

      final body = response.data;
      final statusCode = response.statusCode;

      if (statusCode != null && statusCode >= 400) {
        if (statusCode == 404) {
          return const {};
        }
        if (statusCode == 401) {
          throw const NetworkError('MAL 401 Unauthorized.');
        }
        if (statusCode == 403 || statusCode == 429) {
          throw const NetworkError('MAL rate limited or forbidden.');
        }

        if (body is Map<String, dynamic>) {
          final message = body['message'] as String? ?? 'MAL API error.';
          throw NetworkError('MAL: $message');
        }
        throw NetworkError('MAL API error: $statusCode');
      }

      if (body == null || body.toString().isEmpty) {
        return const {};
      }

      if (body is! Map<String, dynamic>) {
        throw const NetworkError('MAL returned an invalid response.');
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
  MalClient(this._executor, {this.auth});

  final MalExecutor _executor;
  final MalAuthClient? auth;

  static const _fields =
      'id,title,main_picture,alternative_titles,synopsis,mean,media_type,status,genres,num_episodes,start_season,average_episode_duration,pictures';

  Future<List<MalAnime>> searchAnime(String query, {int limit = 20}) async {
    final data = await _executor.execute(
      '/anime',
      queryParameters: {'q': query, 'limit': limit, 'fields': _fields},
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return MalPagedResponse<MalAnime>.fromJson(
      data,
      MalAnime.fromJson,
    ).data.map((n) => n.node).toList();
  }

  Future<MalAnime?> getAnime(int id) async {
    final data = await _executor.execute(
      '/anime/$id',
      queryParameters: {'fields': _fields},
    );
    if (data.isEmpty) return null;
    return MalAnime.fromJson(data);
  }

  Future<List<MalAnime>> getRanking(
    String rankingType, {
    int limit = 20,
  }) async {
    final data = await _executor.execute(
      '/anime/ranking',
      queryParameters: {
        'ranking_type': rankingType,
        'limit': limit,
        'fields': _fields,
      },
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return MalPagedResponse<MalAnime>.fromJson(
      data,
      MalAnime.fromJson,
    ).data.map((n) => n.node).toList();
  }

  Future<List<MalAnime>> getSeasonal(
    int year,
    String season, {
    int limit = 20,
  }) async {
    final data = await _executor.execute(
      '/anime/season/$year/$season',
      queryParameters: {'limit': limit, 'fields': _fields},
    );
    if (data.isEmpty || data['data'] == null) return const [];
    return MalPagedResponse<MalAnime>.fromJson(
      data,
      MalAnime.fromJson,
    ).data.map((n) => n.node).toList();
  }

  Future<MalUser?> getCurrentUser() async {
    try {
      final data = await _executor.execute('/users/@me');
      if (data.isEmpty) return null;
      return MalUser.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  Future<List<MalListEntry>> getUserAnimeList({int limit = 1000}) async {
    final List<MalListEntry> allEntries = [];
    String? nextUrl;
    Map<String, dynamic>? query = {
      'fields': 'list_status,id,title,main_picture,status,num_episodes,start_season,mean,media_type,genres',
      'limit': limit,
    };

    do {
      String path = '/users/@me/animelist';
      if (nextUrl != null) {
        final uri = Uri.parse(nextUrl);
        path = uri.path.replaceAll('/v2', '');
        query = uri.queryParameters;
      }

      final data = await _executor.execute(path, queryParameters: query);
      if (data.isEmpty || data['data'] == null) break;

      final paged = MalListResponse.fromJson(data);
      allEntries.addAll(paged.data);
      nextUrl = paged.paging?.next;
    } while (nextUrl != null);

    return allEntries;
  }

  Future<void> updateListStatus(
    int animeId, {
    String? status,
    bool? isRewatching,
    int? score,
    int? numWatchedEpisodes,
    int? priority,
    int? numTimesRewatched,
    int? rewatchValue,
    String? tags,
    String? comments,
  }) async {
    final data = <String, dynamic>{};
    if (status != null) data['status'] = status;
    if (isRewatching != null) data['is_rewatching'] = isRewatching;
    if (score != null) data['score'] = score;
    if (numWatchedEpisodes != null) {
      data['num_watched_episodes'] = numWatchedEpisodes;
    }
    if (priority != null) data['priority'] = priority;
    if (numTimesRewatched != null) {
      data['num_times_rewatched'] = numTimesRewatched;
    }
    if (rewatchValue != null) data['rewatch_value'] = rewatchValue;
    if (tags != null) data['tags'] = tags;
    if (comments != null) data['comments'] = comments;

    await _executor.execute(
      '/anime/$animeId/my_list_status',
      method: 'PATCH',
      data: data,
    );
  }
}
