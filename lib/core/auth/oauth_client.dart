import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

/// The result of a platform-specific OAuth callback configuration.
///
/// Contains the redirect URI to embed in the authorization URL and token
/// request, and the callback-URL scheme value to pass to the OAuth plugin.
class OAuthCallbackConfig {
  const OAuthCallbackConfig({
    required this.redirectUri,
    required this.callbackUrlScheme,
    this.options = const FlutterWebAuth2Options(),
  });

  /// The redirect_uri value registered with the OAuth provider and included
  /// in the authorization URL and token exchange request.
  final String redirectUri;

  /// The scheme (or full localhost URI string) passed to
  /// [FlutterWebAuth2.authenticate] as [callbackUrlScheme].
  final String callbackUrlScheme;

  /// Plugin options forwarded to [FlutterWebAuth2.authenticate].
  final FlutterWebAuth2Options options;
}

/// Abstraction over the platform OAuth browser flow.
///
/// The domain layer interacts with [OAuthClient] only through
/// [authenticate]. All Flutter / flutter_web_auth_2 types are confined
/// to [FlutterWebAuthClient] in the infrastructure layer.
abstract interface class OAuthClient {
  /// Returns the platform-specific callback configuration.
  OAuthCallbackConfig get callbackConfig;

  /// Opens the authorisation URL in a browser/webview and waits for the
  /// callback URL to be intercepted.
  ///
  /// Returns the full callback URL including query parameters.
  Future<String> authenticate({required String url});
}

/// Production implementation backed by [FlutterWebAuth2].
///
/// Chooses the correct callback strategy at runtime:
///
/// * **Windows / Linux** — uses the [desktop_webview_window] WebView2 path
///   (the default `useWebview: true`).  The WebView intercepts any navigation
///   whose scheme matches [_mobileScheme], so no OS-level protocol handler is
///   required.
///
/// * **Android / iOS / macOS** — uses the platform's native Custom Tabs /
///   ASWebAuthenticationSession flow with the custom [_mobileScheme].
class FlutterWebAuthClient implements OAuthClient {
  static const _mobileScheme = 'flurre';
  static const _mobileRedirectUri = 'flurre://mal-callback';

  // We use a fixed port because MyAnimeList requires an exact redirect_uri match.
  // Dynamic ports cannot be used with MAL.
  static const _desktopRedirectUri = 'http://localhost:43221/callback';

  @override
  OAuthCallbackConfig get callbackConfig {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      return const OAuthCallbackConfig(
        redirectUri: _desktopRedirectUri,
        callbackUrlScheme: 'http://localhost:43221',
        options: FlutterWebAuth2Options(
          useWebview: false, // Use system browser (Chrome/Edge)
        ),
      );
    }

    // Android / iOS: native custom-scheme flow.
    return const OAuthCallbackConfig(
      redirectUri: _mobileRedirectUri,
      callbackUrlScheme: _mobileScheme,
    );
  }

  @override
  Future<String> authenticate({required String url}) {
    final cfg = callbackConfig;
    return FlutterWebAuth2.authenticate(
      url: url,
      callbackUrlScheme: cfg.callbackUrlScheme,
      options: cfg.options,
    );
  }
}
