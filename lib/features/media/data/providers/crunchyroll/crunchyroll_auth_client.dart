// ignore_for_file: prefer_initializing_formals
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';

import '../../../../../core/error/app_error.dart';
import '../../../../../core/storage/secure_storage.dart';
import 'crunchyroll_models.dart';

// ── Storage keys ──────────────────────────────────────────────────────────────

abstract final class _Keys {
  static const accessToken = 'crunchyroll_access_token';
  static const refreshToken = 'crunchyroll_refresh_token';
  static const expiresAt = 'crunchyroll_expires_at';
  static const accountId = 'crunchyroll_account_id';
  static const profileId = 'crunchyroll_profile_id';
}

// ── Abstract executor ─────────────────────────────────────────────────────────

/// Abstraction over the raw auth HTTP call.
/// Production uses [DioCrunchyrollAuthExecutor]; tests inject a fake.
abstract class CrunchyrollAuthExecutor {
  Future<CrunchyrollTokenResponse> exchangeEtpRt({
    required String etpRt,
    required String clientId,
  });

  Future<CrunchyrollTokenResponse> refreshAccessToken({
    required String refreshToken,
    required String clientId,
  });
}

/// Production Dio-based executor.
///
/// NOTE: `beta-api.crunchyroll.com/auth/v1/token` is an **undocumented**
/// endpoint used by Crunchyroll's own web client and documented only
/// through reverse-engineering (see crunchyroll-rs / CrunchyExporter).
/// It may change without notice. The public web client credentials are
/// `noaihdevm_6iyg0a8l0q` (empty secret) and the `etp_rt_cookie` grant
/// requires `device_id`/`device_type`/`device_name`.
class DioCrunchyrollAuthExecutor implements CrunchyrollAuthExecutor {
  static const _tokenUrl = 'https://beta-api.crunchyroll.com/auth/v1/token';

  DioCrunchyrollAuthExecutor(this._dio);
  final Dio _dio;

  static String _uuidV4() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    const hex = '0123456789abcdef';
    String h(int b) => '${hex[b >> 4]}${hex[b & 0x0f]}';
    final p = bytes.map(h).toList();
    return '${p[0]}${p[1]}${p[2]}${p[3]}-'
        '${p[4]}${p[5]}-'
        '${p[6]}${p[7]}-'
        '${p[8]}${p[9]}-'
        '${p[10]}${p[11]}${p[12]}${p[13]}${p[14]}${p[15]}';
  }

  @override
  Future<CrunchyrollTokenResponse> exchangeEtpRt({
    required String etpRt,
    required String clientId,
  }) => _postToken(
    body: {
      'grant_type': 'etp_rt_cookie',
      'scope': 'offline_access',
      'device_id': _uuidV4(),
      'device_name': 'Chrome on Windows',
      'device_type': 'com.crunchyroll.desktop.windows',
    },
    clientId: clientId,
    extraHeaders: {'Cookie': 'etp_rt=$etpRt'},
  );

  @override
  Future<CrunchyrollTokenResponse> refreshAccessToken({
    required String refreshToken,
    required String clientId,
  }) => _postToken(
    body: {
      'grant_type': 'refresh_token',
      'refresh_token': refreshToken,
      'scope': 'offline_access',
    },
    clientId: clientId,
  );

  Future<CrunchyrollTokenResponse> _postToken({
    required Map<String, String> body,
    required String clientId,
    Map<String, String> extraHeaders = const {},
  }) async {
    // Public web client is `noaihdevm_6iyg0a8l0q` with empty secret
    // (see CrunchyExporter / crunchyroll-rs). Legacy `hrho9q3...` pair is
    // kept for backwards compat if the user overrides CR_CLIENT_ID.
    // If CR_CLIENT_ID contains a colon it is treated as `id:secret`.
    String id = clientId;
    String secret = '';
    if (clientId.contains(':')) {
      final idx = clientId.indexOf(':');
      id = clientId.substring(0, idx);
      secret = clientId.substring(idx + 1);
    } else if (id == 'hrho9q3awvsk22u-ts5a') {
      secret = 'ptN9DmytASfzB6omulK8zqLsa73TMScY';
    }
    final basicAuth = base64.encode(utf8.encode('$id:$secret'));

    try {
      final response = await _dio.post<dynamic>(
        _tokenUrl,
        data: body,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {
            'Authorization': 'Basic $basicAuth',
            ...extraHeaders,
          },
          validateStatus: (_) => true,
        ),
      );

      final respBody = response.data;
      if (respBody is! Map<String, dynamic>) {
        throw const NetworkError(
          'Crunchyroll auth returned an unexpected response format.',
        );
      }

      final statusCode = response.statusCode ?? 0;
      if (statusCode == 401 || statusCode == 403) {
        throw const NetworkError(
          'Crunchyroll session expired or invalid. '
          'Please reconnect with a fresh etp_rt cookie.',
        );
      }
      if (statusCode < 200 || statusCode >= 300) {
        final msg =
            respBody['error_description'] ??
            respBody['error'] ??
            'HTTP $statusCode';
        throw NetworkError('Crunchyroll auth error: $msg');
      }

      return CrunchyrollTokenResponse.fromJson(respBody);
    } on AppError {
      rethrow;
    } on DioException catch (e) {
      throw NetworkError(
        'Crunchyroll auth network error: ${e.message ?? e.type.name}',
      );
    } catch (e) {
      throw UnknownError('Crunchyroll auth unexpected error: $e');
    }
  }
}

// ── Auth client ───────────────────────────────────────────────────────────────

/// Manages the Crunchyroll session lifecycle using the `etp_rt` cookie flow.
///
/// SECURITY:
/// - The `etp_rt` cookie is NEVER stored; it is consumed once during the
///   initial exchange and then discarded.
/// - The resulting access/refresh tokens are stored in [SecureStorage] only.
/// - Tokens are never logged, printed, or included in error messages.
/// - [disconnect] deletes all stored credentials.
///
/// AUTHENTICATION MODEL:
/// Crunchyroll does not provide an official third-party OAuth flow.
/// The only available approach is the `etp_rt_cookie` grant type, which
/// requires the user to manually extract their `etp_rt` session cookie from
/// a browser (DevTools → Application → Cookies).  This is an **undocumented
/// mechanism** derived from reverse-engineering.
class CrunchyrollAuthClient {
  CrunchyrollAuthClient({
    required CrunchyrollAuthExecutor executor,
    required SecureStorage storage,
    required String clientId,
  }) : _executor = executor,
       _storage = storage,
       _clientId = clientId;

  final CrunchyrollAuthExecutor _executor;
  final SecureStorage _storage;
  final String _clientId;

  // In-memory cache so callers don't hit storage on every request.
  String? _cachedAccessToken;
  DateTime? _cachedExpiresAt;
  bool _knownDisconnected = false;

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Exchanges a browser-extracted `etp_rt` cookie for an access token.
  ///
  /// The [etpRt] value is sensitive and must not be logged or persisted.
  /// It is used only for this exchange and is then discarded.
  Future<void> authenticateWithEtpRt(String etpRt) async {
    if (_clientId.trim().isEmpty) {
      throw const NetworkError(
        'Crunchyroll client ID not configured. '
        'Rebuild with --dart-define=CR_CLIENT_ID=<web_client_id>.',
      );
    }
    // Allow pasting full cookie string (e.g. "etp_rt=abc; Path=/...").
    var sanitized = etpRt.trim();
    if (sanitized.contains('=')) {
      sanitized =
          sanitized
              .split(';')
              .firstWhere(
                (p) => p.trim().startsWith('etp_rt='),
                orElse: () => sanitized,
              )
              .split('=')
              .last
              .trim();
    }
    sanitized = sanitized.replaceAll('"', '').replaceAll("'", '').trim();
    if (sanitized.isEmpty) {
      throw const NetworkError('etp_rt cookie value must not be empty.');
    }
    final tokens = await _executor.exchangeEtpRt(
      etpRt: sanitized,
      clientId: _clientId,
    );
    await _persist(tokens);
    _knownDisconnected = false;
  }

  /// Returns a valid access token, refreshing silently when necessary.
  ///
  /// Throws [NetworkError] if no session exists or the refresh fails.
  Future<String> getValidAccessToken() async {
    if (_knownDisconnected) {
      throw const NetworkError('No Crunchyroll session. Please reconnect.');
    }

    // Fast path: in-memory cache is still valid with 60 s margin.
    final cached = _cachedAccessToken;
    final expiry = _cachedExpiresAt;
    if (cached != null &&
        expiry != null &&
        expiry.isAfter(DateTime.now().add(const Duration(seconds: 60)))) {
      return cached;
    }

    // Try stored token.
    final stored = await _storage.read(_Keys.accessToken);
    if (stored == null) {
      _knownDisconnected = true;
      throw const NetworkError('No Crunchyroll session. Please reconnect.');
    }

    final expiresAtStr = await _storage.read(_Keys.expiresAt);
    final expiresAt = expiresAtStr != null
        ? DateTime.tryParse(expiresAtStr)
        : null;

    if (expiresAt != null &&
        expiresAt.isAfter(DateTime.now().add(const Duration(seconds: 60)))) {
      _cachedAccessToken = stored;
      _cachedExpiresAt = expiresAt;
      return stored;
    }

    // Access token is expired — try to refresh.
    if (_clientId.trim().isEmpty) {
      throw const NetworkError(
        'Crunchyroll client ID not configured. '
        'Rebuild with --dart-define=CR_CLIENT_ID=<web_client_id>.',
      );
    }
    final refreshToken = await _storage.read(_Keys.refreshToken);
    if (refreshToken == null) {
      throw const NetworkError('No Crunchyroll session. Please reconnect.');
    }
    final tokens = await _executor.refreshAccessToken(
      refreshToken: refreshToken,
      clientId: _clientId,
    );
    await _persist(tokens);
    return _cachedAccessToken!;
  }

  /// Returns true when a persisted Crunchyroll session is present and valid.
  Future<bool> get isAuthenticated async {
    if (_knownDisconnected) return false;
    if (_cachedAccessToken != null && _cachedAccessToken!.isNotEmpty) {
      return true;
    }
    final token = await _storage.read(_Keys.accessToken);
    if (token == null || token.isEmpty) {
      _knownDisconnected = true;
      return false;
    }
    // Verify that we can actually get a valid access token (handles refresh if needed).
    try {
      await getValidAccessToken();
      return true;
    } catch (e) {
      if (e is AppError && e is NetworkError && (e.message.contains('401') || e.message.contains('403') || e.message.contains('400') || e.message.contains('invalid_grant'))) {
        _knownDisconnected = true;
        await disconnect();
        return false;
      }
      // If it's a generic timeout or offline error, we don't want to log the user out!
      // But we can't authenticate them right now.
      return false;
    }
  }

  /// The stored Crunchyroll account ID, or null if not authenticated.
  Future<String?> get accountId => _storage.read(_Keys.accountId);

  /// The stored Crunchyroll profile ID, or null if not authenticated.
  Future<String?> get profileId => _storage.read(_Keys.profileId);

  /// Removes all stored Crunchyroll credentials from secure storage.
  Future<void> disconnect() async {
    _cachedAccessToken = null;
    _cachedExpiresAt = null;
    _knownDisconnected = true;
    await Future.wait([
      _storage.delete(_Keys.accessToken),
      _storage.delete(_Keys.refreshToken),
      _storage.delete(_Keys.expiresAt),
      _storage.delete(_Keys.accountId),
      _storage.delete(_Keys.profileId),
    ]);
  }

  // ── Private ────────────────────────────────────────────────────────────────

  Future<void> _persist(CrunchyrollTokenResponse tokens) async {
    final expiresAt = DateTime.now()
        .add(Duration(seconds: tokens.expiresIn ?? 2700))
        .toUtc()
        .toIso8601String();

    _cachedAccessToken = tokens.accessToken;
    _cachedExpiresAt = DateTime.tryParse(expiresAt);

    await Future.wait([
      _storage.write(_Keys.accessToken, tokens.accessToken),
      if (tokens.refreshToken != null)
        _storage.write(_Keys.refreshToken, tokens.refreshToken!),
      _storage.write(_Keys.expiresAt, expiresAt),
      if (tokens.accountId != null)
        _storage.write(_Keys.accountId, tokens.accountId!),
      if (tokens.profileId != null)
        _storage.write(_Keys.profileId, tokens.profileId!),
    ]);
  }
}
