import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/features/media/data/services/default_crunchyroll_import_service.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_account_provider.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_auth_client.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_client.dart';

class FakeCrunchyrollAuthClient implements CrunchyrollAuthClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCrunchyrollClient implements CrunchyrollClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCrunchyrollAccountProvider extends CrunchyrollAccountProvider {
  FakeCrunchyrollAccountProvider()
    : super(
        authClient: FakeCrunchyrollAuthClient(),
        apiClient: FakeCrunchyrollClient(),
      );
}

void main() {
  group('DefaultCrunchyrollImportService', () {
    test('Initialization works', () {
      final service = DefaultCrunchyrollImportService(
        provider: FakeCrunchyrollAccountProvider(),
      );
      expect(service, isNotNull);
    });
  });
}
