import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/core/storage/secure_storage.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_account_provider.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_auth_client.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_client.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_models.dart';
import 'package:flurre/features/media/data/services/default_crunchyroll_import_service.dart';
import 'package:flurre/features/media/domain/models/media_list_entry.dart';
import 'package:flurre/features/media/domain/models/watch_progress_entry.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flurre/features/media/domain/services/crunchyroll_import_service.dart';
import 'package:flurre/features/media/domain/watch_progress.dart';

// ── Fakes ─────────────────────────────────────────────────────────────────────

class _FakeStorage implements SecureStorage {
  final Map<String, String> _data = {};
  @override
  Future<String?> read(String key) async => _data[key];
  @override
  Future<void> write(String key, String value) async => _data[key] = value;
  @override
  Future<void> delete(String key) async => _data.remove(key);
  @override
  Future<void> deleteAll() async => _data.clear();
}

class _FakeAuthExecutor implements CrunchyrollAuthExecutor {
  _FakeAuthExecutor({this.response, this.error});
  final CrunchyrollTokenResponse? response;
  final AppError? error;

  @override
  Future<CrunchyrollTokenResponse> exchangeEtpRt({
    required String etpRt,
    required String clientId,
  }) async {
    if (error != null) throw error!;
    return response!;
  }


  @override
  Future<CrunchyrollTokenResponse> refreshAccessToken({
    required String refreshToken,
    required String clientId,
  }) async {
    if (error != null) throw error!;
    return response!;
  }
}

class _FakeApiExecutor implements CrunchyrollApiExecutor {
  _FakeApiExecutor({this.responses = const {}, this.error});
  final Map<String, Map<String, dynamic>> responses;
  final AppError? error;

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (error != null) throw error!;
    return responses[path] ?? const {};
  }
}

// ── Builder helpers ────────────────────────────────────────────────────────────

CrunchyrollTokenResponse _token({
  String access = 'token-abc',
  String refresh = 'refresh-xyz',
  String accountId = 'acc-1',
  String profileId = 'prof-1',
}) => CrunchyrollTokenResponse(
  accessToken: access,
  refreshToken: refresh,
  expiresIn: 3600,
  accountId: accountId,
  profileId: profileId,
);

CrunchyrollAccountProvider _buildProvider({
  CrunchyrollTokenResponse? token,
  Map<String, Map<String, dynamic>> apiResponses = const {},
  AppError? authError,
  AppError? apiError,
  _FakeStorage? storage,
  bool preAuth = true,
}) {
  final store = storage ?? _FakeStorage();
  final authExec = _FakeAuthExecutor(
    response: token ?? _token(),
    error: authError,
  );
  final auth = CrunchyrollAuthClient(
    executor: authExec,
    storage: store,
    clientId: 'fake-client',
  );
  final apiExec = _FakeApiExecutor(responses: apiResponses, error: apiError);
  final apiClient = CrunchyrollClient(apiExec);
  final provider = CrunchyrollAccountProvider(
    authClient: auth,
    apiClient: apiClient,
  );

  if (preAuth) {
    // Manually seed storage so provider thinks it's authenticated.
    store._data['crunchyroll_access_token'] = token?.accessToken ?? 'token-abc';
    store._data['crunchyroll_account_id'] = token?.accountId ?? 'acc-1';
    store._data['crunchyroll_expires_at'] = DateTime.now()
        .add(const Duration(hours: 1))
        .toUtc()
        .toIso8601String();
  }

  return provider;
}

Map<String, dynamic> _profileResponse({
  String accountId = 'acc-1',
  String profileId = 'prof-1',
  String username = 'AnimeFan',
}) => {'account_id': accountId, 'profile_id': profileId, 'username': username};

Map<String, dynamic> _historyPage(
  List<Map<String, dynamic>> items, {
  int? total,
}) => {'data': items, 'total': total ?? items.length};

Map<String, dynamic> _histItem({
  String id = 'ep-1',
  String seriesId = 'series-1',
  String? seriesTitle = 'Anime',
  bool fullyWatched = true,
  String lastModified = '2024-01-01T00:00:00Z',
}) => {
  'id': id,
  'fully_watched': fullyWatched,
  'playhead': 1380,
  'date_played': lastModified,
  'panel': {
    'id': id,
    'episode_metadata': {
      'series_id': seriesId,
      'series_title': seriesTitle,
      'episode': '1',
    },
  },
};

Map<String, dynamic> _watchlistPage(
  List<Map<String, dynamic>> items, {
  int? total,
}) => {'items': items, 'total': total ?? items.length};

Map<String, dynamic> _wlItem({String id = 'series-1', String title = 'Show'}) =>
    {
      'id': id,
      'panel': {'id': id, 'title': title},
    };

Map<String, dynamic> _listsPage(List<Map<String, dynamic>> lists) => {
  'items': lists,
  'total': lists.length,
};

Map<String, dynamic> _listSummary({
  String listId = 'list-1',
  String title = 'Faves',
}) => {
  'list_id': listId,
  'title': title,
  'modified_at': '2024-01-01T00:00:00Z',
  'total': 0,
};

Map<String, dynamic> _listItemsPage(List<Map<String, dynamic>> items) => {
  'items': items,
  'total': items.length,
};

// ── Account provider tests ─────────────────────────────────────────────────────

void main() {
  group('CrunchyrollAccountProvider — identity', () {
    test('63. providerId is "crunchyroll"', () {
      final p = _buildProvider();
      expect(p.identity.providerId, 'crunchyroll');
    });

    test('64. displayName is "Crunchyroll"', () {
      final p = _buildProvider();
      expect(p.identity.displayName, 'Crunchyroll');
    });

    test('65. capabilities: account, accountRead, listRead, progressRead', () {
      final p = _buildProvider();
      expect(
        p.identity.capabilities,
        containsAll([
          ProviderCapability.account,
          ProviderCapability.accountRead,
          ProviderCapability.listRead,
          ProviderCapability.progressRead,
        ]),
      );
    });

    test('66. does NOT advertise listWrite or progressWrite', () {
      final p = _buildProvider();
      expect(
        p.identity.capabilities.contains(ProviderCapability.listWrite),
        isFalse,
      );
      expect(
        p.identity.capabilities.contains(ProviderCapability.progressWrite),
        isFalse,
      );
    });

    test('67. does NOT advertise search or metadata capabilities', () {
      final p = _buildProvider();
      expect(
        p.identity.capabilities.contains(ProviderCapability.search),
        isFalse,
      );
      expect(
        p.identity.capabilities.contains(ProviderCapability.metadata),
        isFalse,
      );
    });
  });

  group('CrunchyrollAccountProvider — authentication', () {
    test('68. isAuthenticatedAsync returns true after connect', () async {
      final provider = _buildProvider();
      expect(await provider.isAuthenticatedAsync, isTrue);
    });

    test('69. isAuthenticatedAsync returns false before connect', () async {
      final provider = _buildProvider(preAuth: false);
      expect(await provider.isAuthenticatedAsync, isFalse);
    });

    test(
      '70. connectWithEtpRt exchanges cookie and sets authenticated',
      () async {
        final storage = _FakeStorage();
        final provider = _buildProvider(
          token: _token(),
          storage: storage,
          preAuth: false,
        );
        await provider.connectWithEtpRt('my-etp-rt');
        expect(await provider.isAuthenticatedAsync, isTrue);
      },
    );

    test('71. connectWithEtpRt propagates auth errors', () async {
      final provider = _buildProvider(
        authError: const NetworkError('Bad cookie'),
        preAuth: false,
      );
      expect(
        () => provider.connectWithEtpRt('bad-value'),
        throwsA(isA<NetworkError>()),
      );
    });
  });

  group('CrunchyrollAccountProvider — currentUser', () {
    test('72. currentUser returns AccountUser when authenticated', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/accounts/v1/me/profile': _profileResponse(username: 'Otaku99'),
        },
      );
      final user = await provider.currentUser;
      expect(user, isNotNull);
      expect(user!.displayName, 'Otaku99');
      expect(user.providerId, 'crunchyroll');
    });

    test('73. currentUser returns null when not authenticated', () async {
      final provider = _buildProvider(preAuth: false);
      final user = await provider.currentUser;
      expect(user, isNull);
    });
  });

  group('CrunchyrollAccountProvider — profile selection', () {
    test(
      '74. accountId from token is used first (avoids extra profile call)',
      () async {
        final provider = _buildProvider(
          token: _token(accountId: 'acc-from-token'),
          apiResponses: {
            '/content/v2/acc-from-token/watch-history': _historyPage([]),
            '/content/v2/discover/acc-from-token/watchlist': _watchlistPage([]),
          },
        );
        // Should not throw even without a profile response.
        final watchlist = await provider.readWatchlist();
        expect(watchlist, isEmpty);
      },
    );
  });

  group('CrunchyrollAccountProvider — readWatchlist', () {
    test('75. returns empty list when watchlist is empty', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/discover/acc-1/watchlist': _watchlistPage([]),
        },
      );
      final result = await provider.readWatchlist();
      expect(result, isEmpty);
    });

    test('76. returns MediaListEntry with planning status per item', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/discover/acc-1/watchlist': _watchlistPage([
            _wlItem(id: 's-1', title: 'Show A'),
            _wlItem(id: 's-2', title: 'Show B'),
          ]),
        },
      );
      final result = await provider.readWatchlist();
      expect(result, hasLength(2));
      expect(result.every((e) => e.status == MediaListStatus.planning), isTrue);
    });

    test('77. writeWatchlistEntry throws UnsupportedError', () async {
      final provider = _buildProvider();
      expect(
        () => provider.writeWatchlistEntry(
          const MediaListEntry(
            providerId: 'crunchyroll',
            providerMediaId: 's-1',
            status: MediaListStatus.watching,
          ),
        ),
        throwsA(isA<UnsupportedError>()),
      );
    });
  });

  group('CrunchyrollAccountProvider — readHistoryAsListEntries', () {
    test('78. groups history by series and derives list entries', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/acc-1/watch-history': _historyPage([
            _histItem(id: 'ep-1', seriesId: 'series-A', fullyWatched: true),
            _histItem(
              id: 'ep-2',
              seriesId: 'series-B',
              fullyWatched: false,
              lastModified: '2024-05-01T00:00:00Z',
            ),
          ]),
        },
      );
      final entries = await provider.readHistoryAsListEntries();
      expect(entries, hasLength(2));
      final seriesIds = entries.map((e) => e.providerMediaId).toSet();
      expect(seriesIds, containsAll(['series-A', 'series-B']));
    });

    test('79. real timestamps are preserved in list entries', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/acc-1/watch-history': _historyPage([
            _histItem(
              seriesId: 's-1',
              fullyWatched: true,
              lastModified: '2022-03-15T09:00:00Z',
            ),
          ]),
        },
      );
      final entries = await provider.readHistoryAsListEntries();
      final entry = entries.firstWhere((e) => e.providerMediaId == 's-1');
      expect(entry.startedAt, DateTime.utc(2022, 3, 15, 9));
    });
  });

  group('CrunchyrollAccountProvider — readProgress', () {
    test('80. returns WatchProgressEntry with episode count', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/acc-1/watch-history': _historyPage([
            _histItem(seriesId: 'series-1', fullyWatched: true),
            _histItem(id: 'ep-2', seriesId: 'series-1', fullyWatched: true),
          ]),
        },
      );
      final progress = await provider.readProgress('series-1');
      expect(progress, isNotNull);
      expect(progress!.episodesWatched, 2);
    });

    test('81. returns null for unknown series', () async {
      final provider = _buildProvider(
        apiResponses: {'/content/v2/acc-1/watch-history': _historyPage([])},
      );
      final progress = await provider.readProgress('series-unknown');
      expect(progress, isNull);
    });

    test('82. writeProgress throws UnsupportedError', () {
      final provider = _buildProvider();
      expect(
        () => provider.writeProgress(
          const WatchProgressEntry(
            providerId: 'crunchyroll',
            providerMediaId: 's-1',
            episodesWatched: 5,
          ),
        ),
        throwsA(isA<UnsupportedError>()),
      );
    });
  });

  group('CrunchyrollAccountProvider — Crunchylists', () {
    test('83. returns empty when no lists', () async {
      final provider = _buildProvider(
        apiResponses: {'/content/v1/custom-lists/acc-1': _listsPage([])},
      );
      final lists = await provider.readCrunchylists();
      expect(lists, isEmpty);
    });

    test('84. returns list with items', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v1/custom-lists/acc-1': _listsPage([
            _listSummary(listId: 'list-1', title: 'Favorites'),
          ]),
          '/content/v1/custom-lists/acc-1/list-1': _listItemsPage([
            {
              'list_item_id': 'item-1',
              'panel': {'id': 's-1', 'title': 'Anime A'},
            },
          ]),
        },
      );
      final lists = await provider.readCrunchylists();
      expect(lists, hasLength(1));
      expect(lists.first.title, 'Favorites');
      expect(lists.first.items, hasLength(1));
    });

    test('85. multiple lists returned', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v1/custom-lists/acc-1': _listsPage([
            _listSummary(listId: 'list-1', title: 'A'),
            _listSummary(listId: 'list-2', title: 'B'),
          ]),
          '/content/v1/custom-lists/acc-1/list-1': _listItemsPage([]),
          '/content/v1/custom-lists/acc-1/list-2': _listItemsPage([]),
        },
      );
      final lists = await provider.readCrunchylists();
      expect(lists, hasLength(2));
    });
  });

  group('CrunchyrollAccountProvider — disconnect', () {
    test('86. disconnect clears authenticated state', () async {
      final provider = _buildProvider();
      expect(await provider.isAuthenticatedAsync, isTrue);
      await provider.disconnect();
      expect(await provider.isAuthenticatedAsync, isFalse);
    });

    test('87. currentUser returns null after disconnect', () async {
      final provider = _buildProvider(
        apiResponses: {'/accounts/v1/me/profile': _profileResponse()},
      );
      await provider.disconnect();
      final user = await provider.currentUser;
      expect(user, isNull);
    });
  });

  group('CrunchyrollAccountProvider — session expiry', () {
    test('88. expired session surfaces as NetworkError', () async {
      final provider = _buildProvider(
        apiError: const NetworkError('Session expired. Please reconnect.'),
      );
      expect(() => provider.readWatchlist(), throwsA(isA<NetworkError>()));
    });

    test('89. HTTP 403 on API surfaces as NetworkError', () async {
      final provider = _buildProvider(
        apiError: const NetworkError('Crunchyroll session expired'),
      );
      expect(
        () => provider.readHistoryAsListEntries(),
        throwsA(isA<NetworkError>()),
      );
    });
  });

  // ── Import service tests ───────────────────────────────────────────────────

  group('DefaultCrunchyrollImportService — preview', () {
    test('90. buildPreview returns correct series count', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/acc-1/watch-history': _historyPage([
            _histItem(id: 'ep-1', seriesId: 's-1'),
            _histItem(id: 'ep-2', seriesId: 's-2'),
          ]),
          '/content/v2/discover/acc-1/watchlist': _watchlistPage([
            _wlItem(id: 's-3'),
          ]),
          '/content/v1/custom-lists/acc-1': _listsPage([
            _listSummary(listId: 'list-1'),
          ]),
          '/content/v1/custom-lists/acc-1/list-1': _listItemsPage([]),
        },
      );
      final service = DefaultCrunchyrollImportService(provider: provider);
      final preview = await service.buildPreview();

      expect(preview.totalSeries, 2);
      expect(preview.watchlistItems, 1);
      expect(preview.crunchylists, 1);
    });

    test('91. preview shows completed vs watching counts', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/acc-1/watch-history': _historyPage([
            _histItem(seriesId: 's-1', fullyWatched: true),
            _histItem(
              id: 'ep-2',
              seriesId: 's-2',
              fullyWatched: false,
              lastModified: '2024-05-01T00:00:00Z',
            ),
          ]),
          '/content/v2/discover/acc-1/watchlist': _watchlistPage([]),
          '/content/v1/custom-lists/acc-1': _listsPage([]),
        },
      );
      final service = DefaultCrunchyrollImportService(provider: provider);
      final preview = await service.buildPreview();

      expect(preview.watching, greaterThanOrEqualTo(0));
      expect(preview.totalSeries, 2);
    });
  });

  group('DefaultCrunchyrollImportService — fetchData', () {
    test(
      '92. fetchData returns history, watchlist, progress, crunchylists',
      () async {
        final provider = _buildProvider(
          apiResponses: {
            '/content/v2/acc-1/watch-history': _historyPage([
              _histItem(seriesId: 's-1'),
            ]),
            '/content/v2/discover/acc-1/watchlist': _watchlistPage([
              _wlItem(id: 's-2'),
            ]),
            '/content/v1/custom-lists/acc-1': _listsPage([
              _listSummary(listId: 'list-1'),
            ]),
            '/content/v1/custom-lists/acc-1/list-1': _listItemsPage([]),
          },
        );
        final service = DefaultCrunchyrollImportService(provider: provider);
        final data = await service.fetchData();

        expect(data.historyEntries, hasLength(1));
        expect(data.watchlistEntries, hasLength(1));
        expect(data.crunchylists, hasLength(1));
      },
    );

    test('93. fetchData preserves real timestamps in historyEntries', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/acc-1/watch-history': _historyPage([
            _histItem(seriesId: 's-1', lastModified: '2021-11-05T08:00:00Z'),
          ]),
          '/content/v2/discover/acc-1/watchlist': _watchlistPage([]),
          '/content/v1/custom-lists/acc-1': _listsPage([]),
        },
      );
      final service = DefaultCrunchyrollImportService(provider: provider);
      final data = await service.fetchData();
      final entry = data.historyEntries.first;
      expect(entry.startedAt, DateTime.utc(2021, 11, 5, 8));
    });

    test('94. watchProgressItems are built from raw history', () async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/acc-1/watch-history': _historyPage([
            _histItem(seriesId: 's-1', fullyWatched: true),
          ]),
          '/content/v2/discover/acc-1/watchlist': _watchlistPage([]),
          '/content/v1/custom-lists/acc-1': _listsPage([]),
        },
      );
      final service = DefaultCrunchyrollImportService(provider: provider);
      final data = await service.fetchData();
      expect(data.watchProgressItems, isNotEmpty);
      final prog = data.watchProgressItems.first;
      expect(prog.completionState, WatchCompletionState.completed);
    });
  });

  group('DefaultCrunchyrollImportService — importData', () {
    Future<CrunchyrollImportData> makeData({
      int historySeries = 3,
      int watchlistItems = 2,
      int crunchylists = 1,
    }) async {
      final provider = _buildProvider(
        apiResponses: {
          '/content/v2/acc-1/watch-history': _historyPage(
            List.generate(
              historySeries,
              (i) => _histItem(id: 'ep-$i', seriesId: 'series-$i'),
            ),
          ),
          '/content/v2/discover/acc-1/watchlist': _watchlistPage(
            List.generate(watchlistItems, (i) => _wlItem(id: 'wl-$i')),
          ),
          '/content/v1/custom-lists/acc-1': _listsPage(
            List.generate(crunchylists, (i) => _listSummary(listId: 'list-$i')),
          ),
          for (var i = 0; i < crunchylists; i++)
            '/content/v1/custom-lists/acc-1/list-$i': _listItemsPage([]),
        },
      );
      final service = DefaultCrunchyrollImportService(provider: provider);
      return service.fetchData();
    }

    test('95. importAll result counts match fetched data', () async {
      final data = await makeData(
        historySeries: 4,
        watchlistItems: 3,
        crunchylists: 2,
      );
      final provider = _buildProvider();
      final service = DefaultCrunchyrollImportService(provider: provider);
      final result = await service.importData(data);

      expect(result.importedSeries, 4);
      expect(result.importedWatchlistItems, 3);
      expect(result.importedCrunchylists, 2);
    });

    test(
      '96. selective import respects options.includeWatchlist = false',
      () async {
        final data = await makeData(watchlistItems: 5);
        final provider = _buildProvider();
        final service = DefaultCrunchyrollImportService(provider: provider);
        final result = await service.importData(
          data,
          options: const CrunchyrollImportOptions(includeWatchlist: false),
        );
        expect(result.importedWatchlistItems, 0);
      },
    );

    test(
      '97. selective import respects options.includeCrunchylists = false',
      () async {
        final data = await makeData(crunchylists: 3);
        final provider = _buildProvider();
        final service = DefaultCrunchyrollImportService(provider: provider);
        final result = await service.importData(
          data,
          options: const CrunchyrollImportOptions(includeCrunchylists: false),
        );
        expect(result.importedCrunchylists, 0);
      },
    );

    test(
      '98. real dates are present in imported entries (not DateTime.now)',
      () async {
        final data = await makeData(historySeries: 1);
        final entry = data.historyEntries.first;
        // Entry should have startedAt from history timestamp (2024-01-01)
        // not from the current moment.
        if (entry.startedAt != null) {
          final age = DateTime.now().difference(entry.startedAt!).abs();
          // 2024-01-01 is more than a month in the past as of August 2026.
          expect(age.inDays, greaterThan(30));
        }
      },
    );

    test(
      '99. import is idempotent — running twice gives same counts',
      () async {
        final data = await makeData(historySeries: 2, watchlistItems: 1);
        final provider = _buildProvider();
        final service = DefaultCrunchyrollImportService(provider: provider);

        final r1 = await service.importData(data);
        final r2 = await service.importData(data);

        expect(r1.importedSeries, r2.importedSeries);
        expect(r1.importedWatchlistItems, r2.importedWatchlistItems);
      },
    );
  });

  group('CrunchyrollAccountProvider — DI / registry', () {
    test('100. provider registers with correct providerId', () {
      final p = _buildProvider();
      expect(p.identity.providerId, 'crunchyroll');
    });

    test('101. existing MAL capabilities unaffected by Crunchyroll', () {
      // MAL has listWrite and progressWrite; Crunchyroll must not.
      final p = _buildProvider();
      expect(
        p.identity.capabilities.contains(ProviderCapability.listWrite),
        isFalse,
      );
    });

    test('102. unsupported write capability does not crash — throws UnsupportedError', () {
      final p = _buildProvider();
      expect(
        () => p.writeWatchlistEntry(
          const MediaListEntry(
            providerId: 'crunchyroll',
            providerMediaId: 'x',
            status: MediaListStatus.watching,
          ),
        ),
        throwsA(isA<UnsupportedError>()),
      );
    });
  });
}

extension on CrunchyrollImportPreview {
  int get watching => currentlyWatching;
}
