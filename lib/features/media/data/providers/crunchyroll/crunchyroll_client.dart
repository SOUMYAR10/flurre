// ignore_for_file: prefer_initializing_formals
import 'package:dio/dio.dart';

import '../../../../../core/error/app_error.dart';
import 'crunchyroll_auth_client.dart';
import 'crunchyroll_models.dart';

// ── Abstract executor ─────────────────────────────────────────────────────────

/// Abstraction over Crunchyroll API calls. Tests inject a fake implementation.
abstract class CrunchyrollApiExecutor {
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  });
}

/// Production executor — calls `beta-api.crunchyroll.com`.
///
/// NOTE: All endpoints used here are **undocumented** and subject to change.
/// They are used by Crunchyroll's own web/mobile clients and documented only
/// through reverse-engineering (crunchyroll-rs, CrunchyExporter, etc.).
class DioCrunchyrollApiExecutor implements CrunchyrollApiExecutor {
  static const _baseUrl = 'https://beta-api.crunchyroll.com';

  DioCrunchyrollApiExecutor({
    required Dio dio,
    required CrunchyrollAuthClient authClient,
  }) : _dio = dio,
       _authClient = authClient;

  final Dio _dio;
  final CrunchyrollAuthClient _authClient;

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final token = await _authClient.getValidAccessToken();
    try {
      final url = path.startsWith('http') ? path : '$_baseUrl$path';
      final response = await _dio.get<dynamic>(
        url,
        queryParameters: queryParameters,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          validateStatus: (_) => true,
        ),
      );

      final status = response.statusCode ?? 0;
      final body = response.data;

      if (status == 401 || status == 403) {
        throw const NetworkError(
          'Crunchyroll session expired. Please reconnect.',
        );
      }
      if (status == 404) {
        // Resource not found — callers handle null returns.
        return const {};
      }
      if (status == 429) {
        throw const NetworkError(
          'Crunchyroll rate limit exceeded. Try again later.',
        );
      }
      if (status < 200 || status >= 300) {
        final msg = body is Map
            ? (body['message'] ?? 'HTTP $status')
            : 'HTTP $status';
        throw NetworkError('Crunchyroll API error: $msg');
      }
      if (body is! Map<String, dynamic>) {
        throw const NetworkError(
          'Crunchyroll returned an unexpected response format.',
        );
      }
      return body;
    } on AppError {
      rethrow;
    } on DioException catch (e) {
      throw NetworkError(
        'Crunchyroll network error: ${e.message ?? e.type.name}',
      );
    } catch (e) {
      throw UnknownError('Crunchyroll unexpected error: $e');
    }
  }
}

// ── High-level client ─────────────────────────────────────────────────────────

/// High-level client for the Crunchyroll undocumented Beta API.
///
/// All methods return parsed DTOs. Domain mapping is done by [CrunchyrollMapper].
/// All endpoints are undocumented and may change without notice.
class CrunchyrollClient {
  CrunchyrollClient(this._executor);
  final CrunchyrollApiExecutor _executor;

  // ── Profile ─────────────────────────────────────────────────────────────────

  /// Fetches the core account details to extract the account ID.
  ///
  /// Endpoint: `GET /accounts/v1/me`
  Future<String?> getAccountId() async {
    try {
      final data = await _executor.get('/accounts/v1/me');
      return data['account_id'] as String?;
    } catch (_) {
      return null;
    }
  }

  /// Fetches the account's primary profile.
  ///
  /// Endpoint: `GET /accounts/v1/me/profile` (undocumented)
  Future<CrunchyrollProfile?> getProfile() async {
    final data = await _executor.get('/accounts/v1/me/profile');
    if (data.isEmpty) return null;
    return CrunchyrollProfile.fromJson(data);
  }

  // ── Watch history ────────────────────────────────────────────────────────────

  /// Fetches one page of watch history for [accountId].
  ///
  /// Endpoint: `GET /content/v2/{accountId}/watch-history` (undocumented)
  /// Ordered most-recent first.
  Future<CrunchyrollHistoryPage> getWatchHistoryPage(
    String accountId, {
    int pageSize = 100,
    int page = 1,
  }) async {
    final data = await _executor.get(
      '/content/v2/$accountId/watch-history',
      queryParameters: {'page_size': pageSize, 'page': page},
    );
    return CrunchyrollHistoryPage.fromJson(data);
  }

  /// Fetches ALL watch history pages, concatenated.
  Future<List<CrunchyrollHistoryItem>> getAllWatchHistory(
    String accountId, {
    int pageSize = 100,
  }) async {
    final results = <CrunchyrollHistoryItem>[];
    int page = 1;
    while (true) {
      final paginated = await getWatchHistoryPage(
        accountId,
        pageSize: pageSize,
        page: page,
      );
      results.addAll(paginated.items);
      final total = paginated.total;
      if (total != null && results.length >= total) {
        break;
      }
      if (paginated.items.length < pageSize) {
        break;
      }
      if (paginated.nextPage == null && paginated.items.length < pageSize) {
        break;
      }
      page++;
    }
    return results;
  }

  // ── Watchlist ─────────────────────────────────────────────────────────────────

  /// Fetches one page of the watchlist for [accountId].
  ///
  /// Endpoint: `GET /content/v2/discover/{accountId}/watchlist` (undocumented)
  Future<CrunchyrollWatchlistPage> getWatchlistPage(
    String accountId, {
    int pageSize = 100,
    int start = 0,
  }) async {
    final data = await _executor.get(
      '/content/v2/discover/$accountId/watchlist',
      queryParameters: {'n': pageSize, 'start': start},
    );
    return CrunchyrollWatchlistPage.fromJson(data);
  }

  /// Fetches ALL watchlist pages, concatenated.
  Future<List<CrunchyrollWatchlistItem>> getAllWatchlist(
    String accountId, {
    int pageSize = 100,
  }) async {
    final results = <CrunchyrollWatchlistItem>[];
    int start = 0;
    while (true) {
      final page = await getWatchlistPage(
        accountId,
        pageSize: pageSize,
        start: start,
      );
      results.addAll(page.items);
      final total = page.total;
      if (total != null && results.length >= total) break;
      if (page.items.length < pageSize) break;
      start += page.items.length;
    }
    return results;
  }

  // ── Crunchylists ──────────────────────────────────────────────────────────────

  /// Lists all custom lists (Crunchylists) for [accountId].
  ///
  /// Endpoint: `GET /content/v1/custom-lists/{accountId}` (undocumented)
  /// Note: Crunchylists are a Premium-tier feature; may return empty for
  /// non-Premium accounts.
  Future<List<CrunchyrollListSummary>> getAllLists(String accountId) async {
    final results = <CrunchyrollListSummary>[];
    int start = 0;
    const pageSize = 50;
    while (true) {
      final data = await _executor.get(
        '/content/v1/custom-lists/$accountId',
        queryParameters: {'n': pageSize, 'start': start},
      );
      if (data.isEmpty) break;
      final page = CrunchyrollListsPage.fromJson(data);
      results.addAll(page.lists);
      final total = page.total;
      if (total != null && results.length >= total) break;
      if (page.lists.length < pageSize) break;
      start += page.lists.length;
    }
    return results;
  }

  /// Fetches items for a single Crunchylist.
  ///
  /// Endpoint: `GET /content/v1/custom-lists/{accountId}/{listId}` (undocumented)
  Future<List<CrunchyrollListItemDto>> getListItems(
    String accountId,
    String listId, {
    int pageSize = 50,
  }) async {
    final results = <CrunchyrollListItemDto>[];
    int start = 0;
    while (true) {
      final data = await _executor.get(
        '/content/v1/custom-lists/$accountId/$listId',
        queryParameters: {'n': pageSize, 'start': start},
      );
      if (data.isEmpty) break;
      final page = CrunchyrollListItemsPage.fromJson(data);
      results.addAll(page.items);
      final total = page.total;
      if (total != null && results.length >= total) break;
      if (page.items.length < pageSize) break;
      start += page.items.length;
    }
    return results;
  }

  Future<Map<String, dynamic>>? _cmsConfigFuture;

  Future<Map<String, dynamic>> _getCmsConfig() {
    _cmsConfigFuture ??= _executor.get('/index/v2').then((data) {
      return data['cms'] as Map<String, dynamic>? ?? {};
    });
    return _cmsConfigFuture!;
  }

  Future<Map<String, String>> _getCmsQueryParams() async {
    final config = await _getCmsConfig();
    return {
      'Signature': config['signature'] as String? ?? '',
      'Policy': config['policy'] as String? ?? '',
      'Key-Pair-Id': config['key_pair_id'] as String? ?? '',
      'locale': 'en-US',
    };
  }

  //  CMS (Metadata)

  /// Fetches series metadata.
  Future<CrunchyrollSeriesDto?> getSeries(String seriesId) async {
    final query = await _getCmsQueryParams();
    query['preferred_audio_language'] = 'ja-JP';

    final data = await _executor.get(
      '/content/v2/cms/series/$seriesId',
      queryParameters: query,
    );
    if (data.isEmpty) return null;
    final items =
        data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>?;
    if (items == null || items.isEmpty) return null;
    return CrunchyrollSeriesDto.fromJson(items.first as Map<String, dynamic>);
  }

  /// Fetches seasons for a series.
  Future<List<CrunchyrollSeasonDto>> getSeasons(String seriesId) async {
    final query = await _getCmsQueryParams();
    query['series_id'] = seriesId;
    query['preferred_audio_language'] = 'ja-JP';

    final data = await _executor.get(
      '/content/v2/cms/series/$seriesId/seasons',
      queryParameters: query,
    );
    if (data.isEmpty) return [];
    final items =
        data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(CrunchyrollSeasonDto.fromJson)
        .toList();
  }

  /// Fetches episodes for a season.
  Future<List<CrunchyrollEpisodeDto>> getEpisodes(String seasonId) async {
    final query = await _getCmsQueryParams();
    query['season_id'] = seasonId;
    query['preferred_audio_language'] = 'ja-JP';

    final data = await _executor.get(
      '/content/v2/cms/seasons/$seasonId/episodes',
      queryParameters: query,
    );
    if (data.isEmpty) return [];
    final items =
        data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(CrunchyrollEpisodeDto.fromJson)
        .toList();
  }

  /// Fetches a single episode by ID.
  Future<CrunchyrollEpisodeDto?> getEpisode(String episodeId) async {
    final query = await _getCmsQueryParams();

    final data = await _executor.get(
      '/content/v2/cms/episodes/$episodeId',
      queryParameters: query,
    );
    if (data.isEmpty) return null;
    final items =
        data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>?;
    if (items == null || items.isEmpty) return null;
    return CrunchyrollEpisodeDto.fromJson(items.first as Map<String, dynamic>);
  }

  /// Searches Crunchyroll catalog for series matching [query].
  ///
  /// Endpoint: `GET /content/v2/discover/search` (undocumented)
  /// Returns lightweight DTOs built from panel data.
  Future<List<CrunchyrollSeriesDto>> searchSeries(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final data = await _executor.get(
        '/content/v2/discover/search',
        queryParameters: {
          'q': query,
          'n': 10,
          'type': 'series',
          'locale': 'en-US',
        },
      );
      if (data.isEmpty) return [];
      final rawItems =
          data['items'] as List<dynamic>? ??
          data['data'] as List<dynamic>? ??
          [];
      final results = <CrunchyrollSeriesDto>[];
      for (final raw in rawItems) {
        if (raw is! Map<String, dynamic>) continue;
        final panel = raw['panel'] as Map<String, dynamic>? ?? raw;
        final id = panel['id'] as String?;
        final title = panel['title'] as String?;
        if (id == null || title == null || id.isEmpty || title.isEmpty) {
          continue;
        }
        final desc =
            panel['description'] as String? ?? panel['synopsis'] as String?;
        final images = panel['images'] as Map<String, dynamic>?;
        results.add(
          CrunchyrollSeriesDto(
            id: id,
            title: title,
            description: desc,
            images: images,
          ),
        );
      }
      if (results.isNotEmpty) return results;
    } catch (_) {
      // fall through to CMS browse fallback
    }
    // Fallback: try CMS series browse with search param (bucket)
    try {
      final q = await _getCmsQueryParams();
      q['q'] = query;
      final bucket = (await _getCmsConfig())['bucket'];
      final data = await _executor.get(
        '/cms/v2/$bucket/series',
        queryParameters: q,
      );
      if (data.isEmpty) return [];
      final items =
          data['data'] as List<dynamic>? ??
          data['items'] as List<dynamic>? ??
          [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(CrunchyrollSeriesDto.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
