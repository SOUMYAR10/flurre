import re

with open('lib/features/media/data/providers/anilist/anilist_auth_client.dart', 'r') as f:
    content = f.read()

# add imports
if 'import \\'dart:io\\';' not in content:
    content = content.replace('import \\'dart:math\\';', 'import \\'dart:io\\';\nimport \\'dart:math\\';\nimport \\'package:url_launcher/url_launcher.dart\\';')

# replace _connectImplicit
new_implicit = '''  Future<void> _connectImplicit() async {
    // Custom implicit flow using system browser and local HttpServer to capture fragment.
    final cfg = oauthClient.callbackConfig;
    final uri = Uri.parse(_authUrl).replace(queryParameters: {
      'client_id': clientId,
      'redirect_uri': cfg.redirectUri,
      'response_type': 'token',
    });

    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 43221);
    await launchUrl(uri);
    
    await for (final request in server) {
      if (request.uri.path == '/callback') {
        final token = request.uri.queryParameters['token'];
        if (token != null) {
          request.response.headers.contentType = ContentType.html;
          request.response.write('<html><body><h1>Success!</h1><p>You can close this window now.</p><script>window.close();</script></body></html>');
          await request.response.close();
          await secureStorage.write(_tokenKey, token);
          await server.close();
          return;
        } else {
          // Serve a JS page to capture the fragment and redirect back with it as a query param
          request.response.headers.contentType = ContentType.html;
          request.response.write("""
          <html><body>
          <script>
            if (window.location.hash.includes('access_token=')) {
              const params = new URLSearchParams(window.location.hash.substring(1));
              const t = params.get('access_token');
              window.location.href = '/callback?token=' + t;
            } else {
              document.write('Error: No access token found in URL fragment.');
            }
          </script>
          </body></html>
          """);
          await request.response.close();
        }
      } else {
        request.response.statusCode = 404;
        await request.response.close();
      }
    }
  }'''

content = re.sub(r'  Future<void> _connectImplicit\(\) async \{.*?(?=^  })  }', new_implicit, content, flags=re.MULTILINE | re.DOTALL)

with open('lib/features/media/data/providers/anilist/anilist_auth_client.dart', 'w') as f:
    f.write(content)
