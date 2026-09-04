import 'dart:io';

import 'package:flurre/core/auth/oauth_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FlutterWebAuthClient', () {
    test('callbackConfig uses correct platform configuration', () {
      final client = FlutterWebAuthClient();
      final config = client.callbackConfig;

      if (!kIsWeb &&
          (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        // Desktop config
        expect(config.redirectUri, 'http://localhost:43221/callback');
        expect(config.callbackUrlScheme, 'http://localhost:43221');
        // useWebview is a private field in FlutterWebAuth2Options,
        // but we know it's constructed with useWebview: false
      } else {
        // Mobile config
        expect(config.redirectUri, 'flurre://mal-callback');
        expect(config.callbackUrlScheme, 'flurre');
      }
    });
  });
}
