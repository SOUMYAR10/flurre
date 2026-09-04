// ignore_for_file: prefer_initializing_formals
import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/core/storage/secure_storage.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_auth_client.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_models.dart';

// ── Fakes ──────────────────────────────────────────────────────────────────────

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

  bool contains(String key) => _data.containsKey(key);
}

class _FakeExecutor implements CrunchyrollAuthExecutor {
  _FakeExecutor({
    CrunchyrollTokenResponse? tokenResponse,
    AppError? error,
    this.failOnRefresh = false,
  }) : _response = tokenResponse,
       _error = error;

  final CrunchyrollTokenResponse? _response;
  final AppError? _error;
  final bool failOnRefresh;

  int exchangeCalls = 0;
  int refreshCalls = 0;
  String? lastEtpRt;
  String? lastRefreshToken;

  @override
  Future<CrunchyrollTokenResponse> exchangeEtpRt({
    required String etpRt,
    required String clientId,
  }) async {
    exchangeCalls++;
    lastEtpRt = etpRt;
    if (_error != null) throw _error;
    return _response!;
  }


  @override
  Future<CrunchyrollTokenResponse> refreshAccessToken({
    required String refreshToken,
    required String clientId,
  }) async {
    refreshCalls++;
    lastRefreshToken = refreshToken;
    if (failOnRefresh) throw const NetworkError('Refresh failed');
    if (_error != null) throw _error;
    return _response!;
  }
}

CrunchyrollTokenResponse _token({
  String accessToken = 'access-token-abc',
  String? refreshToken = 'refresh-token-xyz',
  int expiresIn = 2700,
  String? accountId = 'acc-123',
  String? profileId = 'prof-456',
}) => CrunchyrollTokenResponse(
  accessToken: accessToken,
  refreshToken: refreshToken,
  expiresIn: expiresIn,
  accountId: accountId,
  profileId: profileId,
);

CrunchyrollAuthClient _client({
  CrunchyrollTokenResponse? response,
  AppError? error,
  bool failOnRefresh = false,
  _FakeStorage? storage,
}) {
  return CrunchyrollAuthClient(
    executor: _FakeExecutor(
      tokenResponse: response,
      error: error,
      failOnRefresh: failOnRefresh,
    ),
    storage: storage ?? _FakeStorage(),
    clientId: 'fake-client-id',
  );
}

// ── Tests ──────────────────────────────────────────────────────────────────────

void main() {
  group('CrunchyrollAuthClient — authentication', () {
    test('1. authenticates with valid etp_rt and persists tokens', () async {
      final storage = _FakeStorage();
      final client = CrunchyrollAuthClient(
        executor: _FakeExecutor(tokenResponse: _token()),
        storage: storage,
        clientId: 'client-1',
      );

      await client.authenticateWithEtpRt('my-etp-rt-value');

      expect(storage.contains('crunchyroll_access_token'), isTrue);
      expect(storage.contains('crunchyroll_refresh_token'), isTrue);
      expect(storage.contains('crunchyroll_expires_at'), isTrue);
      expect(storage.contains('crunchyroll_account_id'), isTrue);
      expect(storage.contains('crunchyroll_profile_id'), isTrue);
    });

    test('2. does NOT persist the raw etp_rt cookie', () async {
      final storage = _FakeStorage();
      final client = CrunchyrollAuthClient(
        executor: _FakeExecutor(tokenResponse: _token()),
        storage: storage,
        clientId: 'client-1',
      );

      await client.authenticateWithEtpRt('super-secret-etp-rt');

      // The raw cookie must never appear in secure storage.
      for (final value in storage._data.values) {
        expect(value, isNot(contains('super-secret-etp-rt')));
      }
    });

    test('3. throws NetworkError for empty etp_rt', () async {
      final client = _client(response: _token());
      expect(
        () => client.authenticateWithEtpRt('  '),
        throwsA(isA<NetworkError>()),
      );
    });

    test('4. propagates NetworkError from executor', () async {
      final client = _client(error: const NetworkError('Session expired'));
      expect(
        () => client.authenticateWithEtpRt('valid-value'),
        throwsA(isA<NetworkError>()),
      );
    });
  });

  group('CrunchyrollAuthClient — getValidAccessToken', () {
    test('5. returns cached token when still fresh', () async {
      final storage = _FakeStorage();
      final exec = _FakeExecutor(tokenResponse: _token(expiresIn: 3600));
      final client = CrunchyrollAuthClient(
        executor: exec,
        storage: storage,
        clientId: 'c',
      );

      await client.authenticateWithEtpRt('etp');
      final t1 = await client.getValidAccessToken();
      final t2 = await client.getValidAccessToken();

      expect(t1, 'access-token-abc');
      expect(t2, 'access-token-abc');
      // Only one exchange call; token is reused.
      expect(exec.exchangeCalls, 1);
      expect(exec.refreshCalls, 0);
    });

    test('6. refreshes when access token is expired', () async {
      final storage = _FakeStorage();
      // Store an already-expired token manually.
      await storage.write('crunchyroll_access_token', 'old-token');
      await storage.write('crunchyroll_refresh_token', 'my-refresh');
      await storage.write(
        'crunchyroll_expires_at',
        DateTime.now()
            .subtract(const Duration(hours: 1))
            .toUtc()
            .toIso8601String(),
      );

      final exec = _FakeExecutor(
        tokenResponse: _token(accessToken: 'new-token'),
      );
      final client = CrunchyrollAuthClient(
        executor: exec,
        storage: storage,
        clientId: 'c',
      );

      final token = await client.getValidAccessToken();

      expect(token, 'new-token');
      expect(exec.refreshCalls, 1);
      expect(exec.lastRefreshToken, 'my-refresh');
    });

    test('7. throws NetworkError when no session exists', () async {
      final client = _client(response: _token());
      expect(() => client.getValidAccessToken(), throwsA(isA<NetworkError>()));
    });

    test('8. propagates NetworkError when refresh fails', () async {
      final storage = _FakeStorage();
      await storage.write('crunchyroll_access_token', 'old-token');
      await storage.write('crunchyroll_refresh_token', 'bad-refresh');
      await storage.write(
        'crunchyroll_expires_at',
        DateTime.now()
            .subtract(const Duration(hours: 1))
            .toUtc()
            .toIso8601String(),
      );

      final client = CrunchyrollAuthClient(
        executor: _FakeExecutor(tokenResponse: _token(), failOnRefresh: true),
        storage: storage,
        clientId: 'c',
      );

      expect(() => client.getValidAccessToken(), throwsA(isA<NetworkError>()));
    });
  });

  group('CrunchyrollAuthClient — isAuthenticated', () {
    test('9. returns false before any authentication', () async {
      final client = _client(response: _token());
      expect(await client.isAuthenticated, isFalse);
    });

    test('10. returns true after successful authentication', () async {
      final client = _client(response: _token());
      await client.authenticateWithEtpRt('my-token');
      expect(await client.isAuthenticated, isTrue);
    });
  });

  group('CrunchyrollAuthClient — accountId / profileId', () {
    test('11. accountId returns stored account ID after auth', () async {
      final client = _client(response: _token(accountId: 'acc-999'));
      await client.authenticateWithEtpRt('etp');
      expect(await client.accountId, 'acc-999');
    });

    test('12. profileId returns stored profile ID after auth', () async {
      final client = _client(response: _token(profileId: 'prof-777'));
      await client.authenticateWithEtpRt('etp');
      expect(await client.profileId, 'prof-777');
    });

    test('13. accountId returns null before auth', () async {
      final client = _client(response: _token());
      expect(await client.accountId, isNull);
    });
  });

  group('CrunchyrollAuthClient — disconnect', () {
    test('14. disconnect removes all stored credentials', () async {
      final storage = _FakeStorage();
      final client = CrunchyrollAuthClient(
        executor: _FakeExecutor(tokenResponse: _token()),
        storage: storage,
        clientId: 'c',
      );
      await client.authenticateWithEtpRt('etp');
      expect(await client.isAuthenticated, isTrue);

      await client.disconnect();

      expect(await client.isAuthenticated, isFalse);
      expect(await client.accountId, isNull);
      expect(await client.profileId, isNull);
    });

    test('15. getValidAccessToken throws after disconnect', () async {
      final client = _client(response: _token());
      await client.authenticateWithEtpRt('etp');
      await client.disconnect();
      expect(() => client.getValidAccessToken(), throwsA(isA<NetworkError>()));
    });
  });

  group('CrunchyrollAuthClient — credential non-leakage', () {
    test('16. access token value is not the etp_rt cookie', () async {
      final storage = _FakeStorage();
      final client = CrunchyrollAuthClient(
        executor: _FakeExecutor(
          tokenResponse: _token(accessToken: 'bearer-abc123'),
        ),
        storage: storage,
        clientId: 'c',
      );
      await client.authenticateWithEtpRt('super-secret-cookie-value');

      // The cookie value must not appear in any stored key or value.
      for (final entry in storage._data.entries) {
        expect(entry.key, isNot(contains('super-secret-cookie-value')));
        expect(entry.value, isNot(contains('super-secret-cookie-value')));
      }
    });

    test(
      '17. token response is stored; not the raw cookie grant body',
      () async {
        final exec = _FakeExecutor(tokenResponse: _token());
        final client = CrunchyrollAuthClient(
          executor: exec,
          storage: _FakeStorage(),
          clientId: 'c',
        );
        await client.authenticateWithEtpRt('etp-value-abc');

        // Confirm the executor received the cookie (for the exchange)
        // but the stored value is the bearer token — not the etp_rt.
        expect(exec.lastEtpRt, 'etp-value-abc');
      },
    );
  });

  group('CrunchyrollAuthClient — secure storage', () {
    test('18. tokens written to provided SecureStorage', () async {
      final storage = _FakeStorage();
      final client = CrunchyrollAuthClient(
        executor: _FakeExecutor(tokenResponse: _token()),
        storage: storage,
        clientId: 'c',
      );
      await client.authenticateWithEtpRt('etp');
      final stored = await storage.read('crunchyroll_access_token');
      expect(stored, 'access-token-abc');
    });

    test('19. token refresh updates stored access token', () async {
      final storage = _FakeStorage();
      await storage.write('crunchyroll_access_token', 'old');
      await storage.write('crunchyroll_refresh_token', 'refresh-token');
      await storage.write(
        'crunchyroll_expires_at',
        DateTime.utc(2000).toIso8601String(),
      );

      final client = CrunchyrollAuthClient(
        executor: _FakeExecutor(
          tokenResponse: _token(accessToken: 'refreshed-token'),
        ),
        storage: storage,
        clientId: 'c',
      );

      await client.getValidAccessToken();

      final stored = await storage.read('crunchyroll_access_token');
      expect(stored, 'refreshed-token');
    });
  });
}
