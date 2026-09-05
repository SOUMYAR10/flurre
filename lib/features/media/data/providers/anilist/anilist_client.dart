import 'package:dio/dio.dart';

import '../../../../../core/error/app_error.dart';
import 'anilist_models.dart';

// ── GraphQL queries ───────────────────────────────────────────────────────────

const _kMediaFields = '''
  id
  title { romaji english native }
  synonyms
  description(asHtml: false)
  coverImage { large extraLarge }
  bannerImage
  genres
  averageScore
  seasonYear
  status
  format
  episodes
  duration
''';

const _kSearchQuery =
    '''
  query (\$search: String, \$page: Int, \$perPage: Int) {
    Page(page: \$page, perPage: \$perPage) {
      media(search: \$search, type: ANIME, sort: SEARCH_MATCH) {
        $_kMediaFields
      }
    }
  }
''';

const _kMediaLookupQuery =
    '''
  query (\$id: Int) {
    Media(id: \$id, type: ANIME) {
      $_kMediaFields
      airingSchedule(notYetAired: false, perPage: 50) {
        nodes { episode airingAt }
      }
    }
  }
''';

const _kTrendingQuery =
    '''
  query (\$page: Int, \$perPage: Int) {
    Page(page: \$page, perPage: \$perPage) {
      media(type: ANIME, sort: TRENDING_DESC) {
        $_kMediaFields
      }
    }
  }
''';

const _kPopularQuery =
    '''
  query (\$page: Int, \$perPage: Int) {
    Page(page: \$page, perPage: \$perPage) {
      media(type: ANIME, sort: POPULARITY_DESC) {
        $_kMediaFields
      }
    }
  }
''';

const _kSeasonalQuery =
    '''
  query (\$season: MediaSeason, \$seasonYear: Int, \$page: Int, \$perPage: Int) {
    Page(page: \$page, perPage: \$perPage) {
      media(type: ANIME, season: \$season, seasonYear: \$seasonYear, sort: POPULARITY_DESC) {
        $_kMediaFields
      }
    }
  }
''';

const _kRecentlyUpdatedQuery =
    '''
  query (\$page: Int, \$perPage: Int) {
    Page(page: \$page, perPage: \$perPage) {
      media(type: ANIME, sort: UPDATED_AT_DESC, status: RELEASING) {
        $_kMediaFields
      }
    }
  }
''';

// ── Abstract executor (enables testing without network) ────────────────────────

/// Abstraction over the raw HTTP call to the AniList GraphQL endpoint.
///
/// The production implementation uses [DioAnilistExecutor].
/// Tests provide a [FakeAnilistExecutor].
abstract class AnilistExecutor {
  Future<Map<String, dynamic>> execute(
    String query, {
    Map<String, dynamic>? variables,
    String? token,
  });
}

/// Production executor that sends requests via [Dio].
class DioAnilistExecutor implements AnilistExecutor {
  static const String _endpoint = 'https://graphql.anilist.co';

  DioAnilistExecutor(this._dio);

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> execute(
    String query, {
    Map<String, dynamic>? variables,
    String? token,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        _endpoint,
        data: <String, dynamic>{'query': query, 'variables': variables},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
          // AniList reports GraphQL failures via 4xx/5xx statuses with a
          // JSON body (e.g. 404 "Not Found.", 400 validation errors);
          // accept the response and parse the body below instead of
          // letting Dio throw on the status code alone.
          validateStatus: (_) => true,
        ),
      );

      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw const NetworkError('AniList returned an invalid response.');
      }

      final errors = body['errors'];
      if (errors is List<dynamic> && errors.isNotEmpty) {
        final firstError = errors.firstOrNull as Map<String, dynamic>?;
        final message =
            firstError?['message'] as String? ?? 'AniList GraphQL error.';
        // Resource-level "Not Found." (e.g. nonexistent Media id):
        // surface as absent data so getMedia() can return null.
        if (response.statusCode == 404 || firstError?['status'] == 404) {
          return const {};
        }
        throw NetworkError('AniList: $message');
      }

      final data = body['data'] as Map<String, dynamic>?;
      if (data == null) {
        throw const NetworkError('AniList response missing data field.');
      }

      return data;
    } on DioException catch (e) {
      throw NetworkError('AniList network error: ${e.message ?? e.type.name}');
    } on AppError {
      rethrow;
    } catch (e) {
      throw UnknownError('AniList unexpected error: $e');
    }
  }
}

// ── AniList client ─────────────────────────────────────────────────────────────

/// High-level client for the AniList GraphQL API.
///
/// All methods return parsed [AnilistMedia] DTOs.
/// Mapping to domain models is done by [AnilistMapper].
class AnilistClient {
  AnilistClient(this._executor);

  final AnilistExecutor _executor;

  /// Searches AniList for [query] and returns up to [perPage] results.
  Future<List<AnilistMedia>> searchMedia(
    String query, {
    int page = 1,
    int perPage = 20,
  }) async {
    final data = await _executor.execute(
      _kSearchQuery,
      variables: {'search': query, 'page': page, 'perPage': perPage},
    );
    final page0 = data['Page'] as Map<String, dynamic>?;
    if (page0 == null) return const [];
    return AnilistPageMedia.fromJson(page0).mediaList;
  }

  /// Fetches a single media item by its AniList integer ID.
  ///
  /// Includes airing schedule for building per-episode metadata.
  Future<AnilistMedia?> getMedia(int id) async {
    final data = await _executor.execute(
      _kMediaLookupQuery,
      variables: {'id': id},
    );
    final raw = data['Media'] as Map<String, dynamic>?;
    return raw != null ? AnilistMedia.fromJson(raw) : null;
  }

  /// Returns currently trending anime.
  Future<List<AnilistMedia>> getTrending({
    int page = 1,
    int perPage = 20,
  }) async {
    final data = await _executor.execute(
      _kTrendingQuery,
      variables: {'page': page, 'perPage': perPage},
    );
    final page0 = data['Page'] as Map<String, dynamic>?;
    if (page0 == null) return const [];
    return AnilistPageMedia.fromJson(page0).mediaList;
  }

  /// Returns the most popular anime of all time.
  Future<List<AnilistMedia>> getPopular({
    int page = 1,
    int perPage = 20,
  }) async {
    final data = await _executor.execute(
      _kPopularQuery,
      variables: {'page': page, 'perPage': perPage},
    );
    final page0 = data['Page'] as Map<String, dynamic>?;
    if (page0 == null) return const [];
    return AnilistPageMedia.fromJson(page0).mediaList;
  }

  /// Returns anime airing in the given [season] and [year].
  Future<List<AnilistMedia>> getSeasonal(
    String season,
    int year, {
    int page = 1,
    int perPage = 20,
  }) async {
    final data = await _executor.execute(
      _kSeasonalQuery,
      variables: {
        'season': season,
        'seasonYear': year,
        'page': page,
        'perPage': perPage,
      },
    );
    final page0 = data['Page'] as Map<String, dynamic>?;
    if (page0 == null) return const [];
    return AnilistPageMedia.fromJson(page0).mediaList;
  }

  /// Returns recently updated / currently airing anime.
  Future<List<AnilistMedia>> getRecentlyUpdated({
    int page = 1,
    int perPage = 20,
  }) async {
    final data = await _executor.execute(
      _kRecentlyUpdatedQuery,
      variables: {'page': page, 'perPage': perPage},
    );
    final page0 = data['Page'] as Map<String, dynamic>?;
    if (page0 == null) return const [];
    return AnilistPageMedia.fromJson(page0).mediaList;
  }

  Future<Map<String, dynamic>?> getViewer(String token) async {
    final query = '''
      query { Viewer { id name avatar { large } } }
    ''';
    final data = await _executor.execute(query, token: token);
    return data['Viewer'] as Map<String, dynamic>?;
  }

  Future<Map<String, dynamic>?> getMediaListCollection(
    int userId,
    String token, {
    int chunk = 1,
  }) async {
    final query = '''
      query (\$userId: Int, \$chunk: Int) {
        MediaListCollection(userId: \$userId, type: ANIME, chunk: \$chunk) {
          hasNextChunk
          lists {
            name
            status
            entries {
              media {
                id
                title { romaji english }
                coverImage { large }
              }
              status
              score
              progress
              startedAt { year month day }
              completedAt { year month day }
            }
          }
        }
      }
    ''';
    final data = await _executor.execute(
      query,
      variables: {'userId': userId, 'chunk': chunk},
      token: token,
    );
    return data['MediaListCollection'] as Map<String, dynamic>?;
  }
}
