import 'dart:math';

import 'package:dio/dio.dart';

import '../../../../../core/auth/oauth_client.dart';
import '../../../../../core/storage/secure_storage.dart';

class AnilistAuthClient {
  AnilistAuthClient({
    required this.clientId,
    this.clientSecret,
    required this.oauthClient,
    required this.secureStorage,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  final String clientId;
  final String? clientSecret;
  final OAuthClient oauthClient;
  final SecureStorage secureStorage;
  final Dio _dio;

  static const _authUrl = 'https://anilist.co/api/v2/oauth/authorize';
  static const _tokenUrl = 'https://anilist.co/api/v2/oauth/token';
  static const _tokenKey = 'anilist_access_token';

  String _generateState() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<void> connect() async {
    if (clientSecret == null || clientSecret!.isEmpty) {
      throw Exception(
        'Missing ANILIST_CLIENT_SECRET. Please provide it via --dart-define=ANILIST_CLIENT_SECRET=<your_secret>',
      );
    }
    await _connectWithCode();
  }

  Future<void> _connectWithCode() async {
    final cfg = oauthClient.callbackConfig;
    final state = _generateState();

    final uri = Uri.parse(_authUrl).replace(
      queryParameters: {
        'client_id': clientId,
        'redirect_uri': cfg.redirectUri,
        'response_type': 'code',
        'state': state,
      },
    );

    final callbackUriString = await oauthClient.authenticate(
      url: uri.toString(),
    );

    final callbackUri = Uri.parse(callbackUriString);

    // Handle error returned by provider
    final error = callbackUri.queryParameters['error'];
    if (error != null) {
      final desc = callbackUri.queryParameters['error_description'] ?? '';
      throw Exception('AniList OAuth error: $error $desc'.trim());
    }

    // State validation for CSRF protection
    final returnedState = callbackUri.queryParameters['state'];
    if (returnedState != null && returnedState != state) {
      throw Exception('AniList OAuth error: state mismatch (possible CSRF).');
    }

    // Prefer authorization code (query param) – works with localhost redirect
    final code = callbackUri.queryParameters['code'];
    if (code != null && code.isNotEmpty) {
      final token = await _exchangeCode(
        code: code,
        redirectUri: cfg.redirectUri,
      );
      await secureStorage.write(_tokenKey, token);
      return;
    }

    // Some WebView impls return token in fragment even for code flow (fallback)
    final fragment = callbackUri.fragment;
    if (fragment.isNotEmpty) {
      final fragParams = Uri.splitQueryString(fragment);
      final fragToken = fragParams['access_token'];
      if (fragToken != null && fragToken.isNotEmpty) {
        await secureStorage.write(_tokenKey, fragToken);
        return;
      }
    }

    final queryToken = callbackUri.queryParameters['access_token'];
    if (queryToken != null && queryToken.isNotEmpty) {
      await secureStorage.write(_tokenKey, queryToken);
      return;
    }

    throw Exception('Missing access_token in AniList callback');
  }

  Future<String> _exchangeCode({
    required String code,
    required String redirectUri,
  }) async {
    final data = <String, dynamic>{
      'grant_type': 'authorization_code',
      'client_id': clientId,
      'redirect_uri': redirectUri,
      'code': code,
    };
    if (clientSecret != null && clientSecret!.isNotEmpty) {
      data['client_secret'] = clientSecret;
    }
    // AniList docs show JSON, but some clients use form. Try JSON first, fallback to form.
    for (final contentType in [
      Headers.jsonContentType,
      Headers.formUrlEncodedContentType,
    ]) {
      try {
        final resp = await _dio.post<dynamic>(
          _tokenUrl,
          data: data,
          options: Options(
            contentType: contentType,
            validateStatus: (_) => true,
            headers: {'Accept': 'application/json'},
          ),
        );
        final body = resp.data;
        if (resp.statusCode == 200 && body is Map<String, dynamic>) {
          final token = body['access_token'] as String?;
          if (token != null && token.isNotEmpty) return token;
        }
        final err = body is Map ? (body['error'] as String?) : null;
        // If unsupported_grant_type with JSON, retry with form; otherwise throw
        if (err == 'unsupported_grant_type' &&
            contentType == Headers.jsonContentType) {
          continue;
        }
        final msg = body is Map
            ? (body['error'] ?? body['message'] ?? 'HTTP ${resp.statusCode}')
            : 'HTTP ${resp.statusCode}';
        throw Exception('AniList token exchange failed: $msg');
      } on DioException catch (e) {
        if (contentType == Headers.jsonContentType) continue;
        throw Exception(
          'AniList token exchange network error: ${e.message ?? e.type.name}',
        );
      }
    }
    throw Exception('AniList token exchange failed: unsupported_grant_type');
  }

  Future<String?> getAccessToken() async {
    return await secureStorage.read(_tokenKey);
  }

  Future<bool> get isConnected async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> disconnect() async {
    await secureStorage.delete(_tokenKey);
  }
}
