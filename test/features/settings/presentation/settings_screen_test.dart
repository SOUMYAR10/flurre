import 'package:flurre/features/media/domain/models/account_user.dart';
import 'package:flurre/features/media/domain/models/media_list_entry.dart';
import 'package:flurre/features/media/domain/models/watch_progress_entry.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flurre/features/media/domain/providers/provider_identity.dart';
import 'package:flurre/features/media/domain/providers/account_provider.dart';
import 'package:flurre/features/media/domain/services/provider_registry.dart';
import 'package:flurre/features/media/di/media_providers.dart';
import 'package:flurre/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAccountProvider implements AccountProvider {
  bool disconnectCalled = false;

  @override
  final ProviderIdentity identity = const ProviderIdentity(
    providerId: 'mal',
    displayName: 'MyAnimeList',
    capabilities: {ProviderCapability.account},
  );

  @override
  bool get isAuthenticated => true;

  @override
  Future<AccountUser?> get currentUser async => const AccountUser(
    providerId: 'mal',
    userId: '1',
    displayName: 'TestUser',
  );

  Future<void> connect() async {}

  @override
  Future<void> disconnect() async {
    disconnectCalled = true;
  }

  @override
  Future<List<MediaListEntry>> readWatchlist() async => [];

  @override
  Future<void> writeWatchlistEntry(MediaListEntry entry) async {}

  @override
  Future<WatchProgressEntry?> readProgress(String mediaId) async => null;

  @override
  Future<void> writeProgress(WatchProgressEntry progress) async {}
}

void main() {
  group('SettingsScreen Disconnect tests', () {
    late FakeAccountProvider fakeProvider;

    setUp(() {
      fakeProvider = FakeAccountProvider();
    });

    Widget buildSubject() {
      return ProviderScope(
        overrides: [
          providerRegistryProvider.overrideWith((ref) {
            final registry = ProviderRegistry();
            registry.registerAccountProvider(fakeProvider);
            return registry;
          }),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      );
    }

    testWidgets('Disconnect opens confirmation dialog', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Disconnect'));
      await tester.pumpAndSettle();

      expect(find.text('Disconnect MyAnimeList?'), findsOneWidget);
    });

    testWidgets('Cancel does not disconnect', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Disconnect'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(fakeProvider.disconnectCalled, isFalse);
      expect(find.text('Disconnect MyAnimeList?'), findsNothing);
    });

    testWidgets('Confirm disconnects', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Disconnect'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.text('Disconnect').last,
      ); // The button in the dialog
      await tester.pumpAndSettle();

      expect(fakeProvider.disconnectCalled, isTrue);
    });

    testWidgets('Correct dialog wording', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Disconnect'));
      await tester.pumpAndSettle();

      expect(find.text('Disconnect MyAnimeList?'), findsOneWidget);
      expect(
        find.text(
          'Disconnecting MyAnimeList will stop account synchronization and remove the saved session from Flurre. All imported library entries and watch progress from this provider will be permanently deleted from your local database.',
        ),
        findsOneWidget,
      );
    });
  });
}
