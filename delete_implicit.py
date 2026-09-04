import re
with open('lib/features/media/data/providers/anilist/anilist_auth_client.dart', 'r') as f:
    content = f.read()

# Remove the custom _connectImplicit block
content = re.sub(r'  Future<void> _connectImplicit\(\) async \{.*?(?=^  Future<String> _exchangeCode)', '', content, flags=re.MULTILINE | re.DOTALL)
# Remove dart:io import
content = content.replace(\"import 'dart:io';\\n\", '')
# Remove url_launcher import
content = content.replace(\"import 'package:url_launcher/url_launcher.dart';\\n\", '')

with open('lib/features/media/data/providers/anilist/anilist_auth_client.dart', 'w') as f:
    f.write(content)
