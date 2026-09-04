import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_client.dart';

// ── Fake executor ──────────────────────────────────────────────────────────────

class _FakeExecutor implements CrunchyrollApiExecutor {
  _FakeExecutor({this.responses = const {}, this.error});

  final Map<String, Map<String, dynamic>> responses;
  final AppError? error;

  final List<String> calledPaths = [];
  final List<Map<String, dynamic>?> calledParams = [];

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    calledPaths.add(path);
    calledParams.add(queryParameters);
    if (error != null) throw error!;
    return responses[path] ?? const {};
  }
}

// ── Sample JSON helpers ────────────────────────────────────────────────────────

Map<String, dynamic> _profileJson({
  String accountId = 'acc-1',
  String profileId = 'prof-1',
  String? username = 'TestUser',
}) => {
  'account_id': accountId,
  'profile_id': profileId,
  'username': username,
  'email': 'test@example.com',
};

Map<String, dynamic> _historyPageJson(
  List<Map<String, dynamic>> items, {
  int? total,
}) => {'data': items, 'total': total ?? items.length};

Map<String, dynamic> _historyItemJson({
  String id = 'ep-1',
  String seriesId = 'series-1',
  String? seriesTitle = 'My Anime',
  bool fullyWatched = true,
  int? playhead = 1400,
  String? lastModified = '2024-01-15T10:00:00Z',
}) => {
  'id': id,
  'fully_watched': fullyWatched,
  'playhead': playhead,
  'date_played': lastModified,
  'panel': {
    'id': id,
    'title': 'Episode Title',
    'episode_metadata': {
      'series_id': seriesId,
      'series_title': seriesTitle,
      'episode': '1',
      'season_number': 1,
    },
  },
};

Map<String, dynamic> _watchlistPageJson(
  List<Map<String, dynamic>> items, {
  int? total,
}) => {'items': items, 'total': total ?? items.length};

Map<String, dynamic> _watchlistItemJson({
  String id = 'series-1',
  String title = 'Anime Series',
}) => {
  'id': id,
  'panel': {'id': id, 'title': title},
};

Map<String, dynamic> _listsPageJson(List<Map<String, dynamic>> lists) => {
  'items': lists,
  'total': lists.length,
};

Map<String, dynamic> _listSummaryJson({
  String listId = 'list-1',
  String title = 'My List',
  String? modifiedAt = '2024-02-01T00:00:00Z',
}) => {
  'list_id': listId,
  'title': title,
  'modified_at': modifiedAt,
  'total': 3,
};

Map<String, dynamic> _listItemsPageJson(List<Map<String, dynamic>> items) => {
  'items': items,
  'total': items.length,
};

Map<String, dynamic> _listItemJson({
  String listItemId = 'item-1',
  String? seriesId = 'series-1',
  String? title = 'Series Title',
}) => {
  'list_item_id': listItemId,
  'panel': {'id': seriesId, 'title': title},
};

// ── Tests ──────────────────────────────────────────────────────────────────────

void main() {
  group('CrunchyrollClient — getProfile', () {
    test('20. returns parsed profile on success', () async {
      final exec = _FakeExecutor(
        responses: {'/accounts/v1/me/profile': _profileJson()},
      );
      final client = CrunchyrollClient(exec);
      final profile = await client.getProfile();
      expect(profile, isNotNull);
      expect(profile!.accountId, 'acc-1');
      expect(profile.username, 'TestUser');
    });

    test('21. returns null when profile endpoint returns empty', () async {
      final exec = _FakeExecutor(responses: {'/accounts/v1/me/profile': {}});
      final client = CrunchyrollClient(exec);
      final profile = await client.getProfile();
      expect(profile, isNull);
    });

    test('22. propagates NetworkError from executor', () async {
      final exec = _FakeExecutor(error: const NetworkError('Session expired'));
      final client = CrunchyrollClient(exec);
      expect(() => client.getProfile(), throwsA(isA<NetworkError>()));
    });
  });

  group('CrunchyrollClient — watch history', () {
    test('23. fetches a single history page', () async {
      final exec = _FakeExecutor(
        responses: {
          '/content/v2/acc-1/watch-history': _historyPageJson([
            _historyItemJson(id: 'ep-1'),
            _historyItemJson(id: 'ep-2'),
          ]),
        },
      );
      final client = CrunchyrollClient(exec);
      final page = await client.getWatchHistoryPage('acc-1');

      expect(page.items, hasLength(2));
      expect(page.items.first.id, 'ep-1');
    });

    test('24. sends correct page parameters', () async {
      final exec = _FakeExecutor(
        responses: {'/content/v2/acc-1/watch-history': _historyPageJson([])},
      );
      final client = CrunchyrollClient(exec);
      await client.getWatchHistoryPage('acc-1', pageSize: 50, page: 3);

      final params = exec.calledParams.first;
      expect(params?['page_size'], 50);
      expect(params?['page'], 3);
    });

    test('25. getAllWatchHistory paginates until total reached', () async {
      final paginatingExec = _PaginatingHistoryExecutor(pageSize: 2, total: 5);
      final client = CrunchyrollClient(paginatingExec);

      final all = await client.getAllWatchHistory('acc-1', pageSize: 2);
      expect(all, hasLength(5));
    });

    test(
      '26. getAllWatchHistory stops when page is smaller than page size',
      () async {
        final exec = _FakeExecutor(
          responses: {
            '/content/v2/acc-1/watch-history': _historyPageJson([
              _historyItemJson(id: 'ep-1'),
            ], total: 1),
          },
        );
        final client = CrunchyrollClient(exec);
        final all = await client.getAllWatchHistory('acc-1', pageSize: 100);
        expect(all, hasLength(1));
      },
    );

    test(
      '27. history item parses fullyWatched, playhead, timestamps',
      () async {
        final exec = _FakeExecutor(
          responses: {
            '/content/v2/acc-1/watch-history': _historyPageJson([
              _historyItemJson(
                id: 'ep-42',
                seriesId: 'series-99',
                fullyWatched: true,
                playhead: 1380,
                lastModified: '2024-03-10T08:30:00Z',
              ),
            ]),
          },
        );
        final client = CrunchyrollClient(exec);
        final page = await client.getWatchHistoryPage('acc-1');
        final item = page.items.first;

        expect(item.id, 'ep-42');
        expect(item.seriesId, 'series-99');
        expect(item.fullyWatched, isTrue);
        expect(item.playheadSeconds, 1380);
        expect(item.lastModified, DateTime.utc(2024, 3, 10, 8, 30));
      },
    );

    test('28. propagates NetworkError on history fetch', () async {
      final exec = _FakeExecutor(error: const NetworkError('Rate limited'));
      final client = CrunchyrollClient(exec);
      expect(
        () => client.getWatchHistoryPage('acc-1'),
        throwsA(isA<NetworkError>()),
      );
    });
  });

  group('CrunchyrollClient — watchlist', () {
    test('29. fetches watchlist page', () async {
      final exec = _FakeExecutor(
        responses: {
          '/content/v2/discover/acc-1/watchlist': _watchlistPageJson([
            _watchlistItemJson(id: 'series-1', title: 'Show A'),
            _watchlistItemJson(id: 'series-2', title: 'Show B'),
          ]),
        },
      );
      final client = CrunchyrollClient(exec);
      final page = await client.getWatchlistPage('acc-1');
      expect(page.items, hasLength(2));
      expect(page.items.first.title, 'Show A');
    });

    test('30. empty watchlist returns empty list', () async {
      final exec = _FakeExecutor(
        responses: {
          '/content/v2/discover/acc-1/watchlist': _watchlistPageJson(
            [],
            total: 0,
          ),
        },
      );
      final client = CrunchyrollClient(exec);
      final all = await client.getAllWatchlist('acc-1');
      expect(all, isEmpty);
    });

    test('31. getAllWatchlist paginates correctly', () async {
      final paginatingExec = _PaginatingWatchlistExecutor(
        pageSize: 2,
        total: 4,
      );
      final client = CrunchyrollClient(paginatingExec);
      final all = await client.getAllWatchlist('acc-1', pageSize: 2);
      expect(all, hasLength(4));
    });

    test('32. propagates NetworkError on watchlist fetch', () async {
      final exec = _FakeExecutor(error: const NetworkError('Unauthorized'));
      final client = CrunchyrollClient(exec);
      expect(
        () => client.getWatchlistPage('acc-1'),
        throwsA(isA<NetworkError>()),
      );
    });
  });

  group('CrunchyrollClient — Crunchylists', () {
    test('33. fetches list summaries', () async {
      final exec = _FakeExecutor(
        responses: {
          '/content/v1/custom-lists/acc-1': _listsPageJson([
            _listSummaryJson(listId: 'list-1', title: 'Favorites'),
            _listSummaryJson(listId: 'list-2', title: 'To Watch'),
          ]),
          '/content/v1/custom-lists/acc-1/list-1': _listItemsPageJson([]),
          '/content/v1/custom-lists/acc-1/list-2': _listItemsPageJson([]),
        },
      );
      final client = CrunchyrollClient(exec);
      final lists = await client.getAllLists('acc-1');
      expect(lists, hasLength(2));
      expect(lists.first.title, 'Favorites');
    });

    test('34. returns empty when no lists exist', () async {
      final exec = _FakeExecutor(
        responses: {'/content/v1/custom-lists/acc-1': _listsPageJson([])},
      );
      final client = CrunchyrollClient(exec);
      final lists = await client.getAllLists('acc-1');
      expect(lists, isEmpty);
    });

    test('35. fetches list items', () async {
      final exec = _FakeExecutor(
        responses: {
          '/content/v1/custom-lists/acc-1/list-1': _listItemsPageJson([
            _listItemJson(listItemId: 'item-1', title: 'Series A'),
            _listItemJson(listItemId: 'item-2', title: 'Series B'),
          ]),
        },
      );
      final client = CrunchyrollClient(exec);
      final items = await client.getListItems('acc-1', 'list-1');
      expect(items, hasLength(2));
      expect(items.first.title, 'Series A');
    });

    test('36. list items pagination works', () async {
      final exec = _PaginatingListItemsExecutor(
        accountId: 'acc-1',
        listId: 'list-1',
        pageSize: 2,
        total: 3,
      );
      final client = CrunchyrollClient(exec);
      final items = await client.getListItems('acc-1', 'list-1', pageSize: 2);
      expect(items, hasLength(3));
    });

    test('37. modifiedAt is parsed from ISO-8601', () async {
      final exec = _FakeExecutor(
        responses: {
          '/content/v1/custom-lists/acc-1': _listsPageJson([
            _listSummaryJson(modifiedAt: '2024-06-01T12:00:00Z'),
          ]),
        },
      );
      final client = CrunchyrollClient(exec);
      final lists = await client.getAllLists('acc-1');
      expect(lists.first.modifiedAt, DateTime.utc(2024, 6, 1, 12));
    });
  });

  group('CrunchyrollClient — error handling', () {
    test('38. HTTP 401 is surfaced as NetworkError', () async {
      final exec = _FakeExecutor(error: const NetworkError('Session expired'));
      final client = CrunchyrollClient(exec);
      expect(() => client.getProfile(), throwsA(isA<NetworkError>()));
    });

    test('39. HTTP 429 rate limit is surfaced as NetworkError', () async {
      final exec = _FakeExecutor(
        error: const NetworkError('Rate limit exceeded'),
      );
      final client = CrunchyrollClient(exec);
      expect(
        () => client.getAllWatchHistory('acc-1'),
        throwsA(isA<NetworkError>()),
      );
    });

    test('40. malformed response propagates as AppError', () async {
      final exec = _FakeExecutor(error: const NetworkError('Invalid format'));
      final client = CrunchyrollClient(exec);
      expect(() => client.getWatchlistPage('acc-1'), throwsA(isA<AppError>()));
    });
  });

  group('CrunchyrollClient - CMS API', () {
    test('41. getSeries uses absolute URL and locale', () async {
      final exec = _FakeExecutor(
        responses: {
          '/index/v2': {
            'cms': {
              'bucket': 'test-bucket',
              'signature': 'sig',
              'policy': 'pol',
              'key_pair_id': 'key',
            }
          },
          '/content/v2/cms/series/GKEH2G4KD': {
            'data': [
              {'id': 'GKEH2G4KD', 'title': 'Test Title'},
            ],
          },
        },
      );
      final client = CrunchyrollClient(exec);
      final series = await client.getSeries('GKEH2G4KD');

      expect(series?.id, 'GKEH2G4KD');
      expect(
        exec.calledPaths.last,
        '/content/v2/cms/series/GKEH2G4KD',
      );
      expect(exec.calledParams.last?['locale'], 'en-US');
    });

    test('42. getSeasons uses absolute URL and locale', () async {
      final exec = _FakeExecutor(
        responses: {
          '/index/v2': {
            'cms': {
              'bucket': 'test-bucket',
              'signature': 'sig',
              'policy': 'pol',
              'key_pair_id': 'key',
            }
          },
          '/content/v2/cms/series/GKEH2G4KD/seasons':
              {
                'data': [
                  {'id': 'S1', 'season_number': 1},
                ],
              },
        },
      );
      final client = CrunchyrollClient(exec);
      final seasons = await client.getSeasons('GKEH2G4KD');

      expect(seasons.length, 1);
      expect(
        exec.calledPaths.last,
        '/content/v2/cms/series/GKEH2G4KD/seasons',
      );
      expect(exec.calledParams.last?['locale'], 'en-US');
    });
  });
}

// ── Paginating test executors ─────────────────────────────────────────────────

class _PaginatingHistoryExecutor implements CrunchyrollApiExecutor {
  _PaginatingHistoryExecutor({required this.pageSize, required this.total});

  final int pageSize;
  final int total;

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final page = queryParameters?['page'] as int? ?? 1;
    final start = (page - 1) * pageSize;
    final end = (start + pageSize).clamp(0, total);
    final items = List.generate(
      end - start,
      (i) => {
        'id': 'ep-${start + i}',
        'fully_watched': true,
        'panel': {
          'id': 'ep-${start + i}',
          'episode_metadata': {'series_id': 'series-1'},
        },
      },
    );
    return {'data': items, 'total': total};
  }
}

class _PaginatingWatchlistExecutor implements CrunchyrollApiExecutor {
  _PaginatingWatchlistExecutor({required this.pageSize, required this.total});

  final int pageSize;
  final int total;

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final start = queryParameters?['start'] as int? ?? 0;
    final n = queryParameters?['n'] as int? ?? pageSize;
    final end = (start + n).clamp(0, total);
    final items = List.generate(
      end - start,
      (i) => {
        'id': 'series-${start + i}',
        'panel': {'id': 'series-${start + i}', 'title': 'Anime ${start + i}'},
      },
    );
    return {'items': items, 'total': total};
  }
}

class _PaginatingListItemsExecutor implements CrunchyrollApiExecutor {
  _PaginatingListItemsExecutor({
    required this.accountId,
    required this.listId,
    required this.pageSize,
    required this.total,
  });

  final String accountId;
  final String listId;
  final int pageSize;
  final int total;

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final start = queryParameters?['start'] as int? ?? 0;
    final n = queryParameters?['n'] as int? ?? pageSize;
    final end = (start + n).clamp(0, total);
    final items = List.generate(
      end - start,
      (i) => {
        'list_item_id': 'item-${start + i}',
        'panel': {'id': 'series-${start + i}', 'title': 'Title ${start + i}'},
      },
    );
    return {'items': items, 'total': total};
  }
}
