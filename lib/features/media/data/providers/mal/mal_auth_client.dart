import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../../core/auth/oauth_client.dart';
import '../../../../../core/storage/secure_storage.dart';

/// Handles MyAnimeList OAuth 2.0 Authorization Code flow with PKCE.
///
/// Security invariants:
/// * Access tokens and refresh tokens are written only to [SecureStorage].
/// * Client ID, authorization codes, and tokens are never logged or printed.
/// * The `state` parameter is generated per-login and validated on callback.
/// * `redirect_uri` is included in both the authorization request and the
///   token exchange request, as required by MAL's OAuth server.
class MalAuthClient {
  MalAuthClient({
    required this.clientId,
    required this.oauthClient,
    required this.secureStorage,
    required this.dio,
  });

  final String clientId;
  final OAuthClient oauthClient;
  final SecureStorage secureStorage;
  final Dio dio;

  static const _authUrl = 'https://myanimelist.net/v1/oauth2/authorize';
  static const _tokenUrl = 'https://myanimelist.net/v1/oauth2/token';

  static const _accessTokenKey = 'mal_access_token';
  static const _refreshTokenKey = 'mal_refresh_token';

  bool _isRefreshing = false;
  Future<bool>? _refreshFuture;
  String? _cachedAccessToken;

  // ── PKCE ─────────────────────────────────────────────────────────────────

  /// Generates a PKCE code verifier / challenge using the `plain` method.
  ///
  /// MAL supports only `plain` as of the current API version. The verifier
  /// doubles as the challenge.
  String _generateCodeVerifier() {
    final random = Random.secure();
    final values = List<int>.generate(128, (_) => random.nextInt(256));
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~';
    return List.generate(128, (i) => chars[values[i] % chars.length]).join();
  }

  /// Generates a cryptographically random `state` value.
  String _generateState() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  // ── Login ─────────────────────────────────────────────────────────────────

  /// Initiates the OAuth Authorization Code + PKCE login flow.
  ///
  /// On Windows/Linux: opens a desktop WebView2 window and intercepts
  /// the `flurre://mal-callback` redirect at the Dart level.
  ///
  /// On Android/iOS/macOS: uses native Custom Tabs /
  /// ASWebAuthenticationSession with the same custom URI scheme.
  Future<void> login() async {
    final codeVerifier = _generateCodeVerifier();
    // MAL uses plain method: challenge == verifier.
    final codeChallenge = codeVerifier;
    final state = _generateState();

    final callbackCfg = oauthClient.callbackConfig;

    final authUri = Uri.parse(_authUrl).replace(
      queryParameters: {
        'response_type': 'code',
        'client_id': clientId,
        'redirect_uri': callbackCfg.redirectUri,
        'code_challenge': codeChallenge,
        'code_challenge_method': 'plain',
        'state': state,
      },
    );

    final resultUrl = await oauthClient.authenticate(url: authUri.toString());

    final resultUri = Uri.parse(resultUrl);

    // State validation — prevents CSRF.
    final returnedState = resultUri.queryParameters['state'];
    if (returnedState != state) {
      throw Exception(
        'MAL OAuth error: state mismatch (possible CSRF). Login aborted.',
      );
    }

    final error = resultUri.queryParameters['error'];
    if (error != null) {
      final desc = resultUri.queryParameters['error_description'] ?? '';
      throw Exception('MAL OAuth error: $error. $desc'.trim());
    }

    final code = resultUri.queryParameters['code'];
    if (code == null || code.isEmpty) {
      throw Exception('MAL OAuth error: no authorization code returned.');
    }

    await _exchangeCode(
      code: code,
      codeVerifier: codeVerifier,
      redirectUri: callbackCfg.redirectUri,
    );
  }

  // ── Token exchange ────────────────────────────────────────────────────────

  Future<void> _exchangeCode({
    required String code,
    required String codeVerifier,
    required String redirectUri,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      _tokenUrl,
      data: {
        'client_id': clientId,
        'code': code,
        'code_verifier': codeVerifier,
        'grant_type': 'authorization_code',
        'redirect_uri': redirectUri,
      },
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        validateStatus: (_) => true,
      ),
    );

    final data = response.data;
    if (response.statusCode != 200 ||
        data == null ||
        !data.containsKey('access_token')) {
      throw Exception(
        'MAL token exchange failed (HTTP ${response.statusCode}).',
      );
    }

    final newAccess = data['access_token'] as String;
    _cachedAccessToken = newAccess;
    await secureStorage.write(_accessTokenKey, newAccess);
    if (data.containsKey('refresh_token')) {
      await secureStorage.write(
        _refreshTokenKey,
        data['refresh_token'] as String,
      );
    }
  }

  // ── State helpers ─────────────────────────────────────────────────────────

  Future<void> init() async {
    try {
      // Add a 5-second timeout to prevent secure storage hangs on Windows
      _cachedAccessToken = await secureStorage
          .read(_accessTokenKey)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      // If secure storage fails or times out, debug log but don't crash.
      // Token will be read on-demand when needed.
      debugPrint('MAL secure storage init failed: $e');
    }
  }

  bool get isAuthenticated => _cachedAccessToken != null;

  Future<String?> getAccessToken() async {
    return _cachedAccessToken ?? await secureStorage.read(_accessTokenKey);
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    _cachedAccessToken = null;
    await secureStorage.delete(_accessTokenKey);
    await secureStorage.delete(_refreshTokenKey);
  }

  // ── Refresh ───────────────────────────────────────────────────────────────

  Future<bool> refresh() async {
    if (_isRefreshing) return _refreshFuture!;
    _isRefreshing = true;
    _refreshFuture = _doRefresh();
    final result = await _refreshFuture!;
    _isRefreshing = false;
    return result;
  }

  Future<bool> _doRefresh() async {
    final refreshToken = await secureStorage.read(_refreshTokenKey);
    if (refreshToken == null) {
      await logout();
      return false;
    }

    try {
      final response = await dio.post<Map<String, dynamic>>(
        _tokenUrl,
        data: {
          'client_id': clientId,
          'grant_type': 'refresh_token',
          'refresh_token': refreshToken,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          validateStatus: (_) => true,
        ),
      );

      final data = response.data;
      if (response.statusCode != 200 ||
          data == null ||
          !data.containsKey('access_token')) {
        await logout();
        return false;
      }

      final newAccess = data['access_token'] as String;
      _cachedAccessToken = newAccess;
      await secureStorage.write(_accessTokenKey, newAccess);
      if (data.containsKey('refresh_token')) {
        await secureStorage.write(
          _refreshTokenKey,
          data['refresh_token'] as String,
        );
      }
      return true;
    } catch (_) {
      await logout();
      return false;
    }
  }
}
