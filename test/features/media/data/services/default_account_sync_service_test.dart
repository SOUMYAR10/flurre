import 'package:flurre/features/media/data/services/default_account_sync_service.dart';
import 'package:flurre/features/media/domain/models/media_list_entry.dart';
import 'package:flurre/features/media/domain/models/watch_progress_entry.dart';
import 'package:flurre/features/media/domain/models/account_user.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flurre/features/media/domain/providers/account_provider.dart';
import 'package:flurre/features/media/domain/providers/provider_identity.dart';
import 'package:flurre/features/media/domain/services/provider_registry.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAccountProvider implements AccountProvider {
  FakeAccountProvider({
    required this.providerId,
    required this.capabilities,
    this.isAuthenticated = true,
  });

  final String providerId;
  final Set<ProviderCapability> capabilities;

  @override
  bool isAuthenticated;

  @override
  ProviderIdentity get identity => ProviderIdentity(
    providerId: providerId,
    displayName: 'Test $providerId',
    capabilities: capabilities,
  );

  @override
  Future<AccountUser?> get currentUser async => null;

  @override
  Future<void> disconnect() async {}

  bool wasProgressWritten = false;
  WatchProgressEntry? writtenProgress;

  WatchProgressEntry? readProgressReturn;

  @override
  Future<WatchProgressEntry?> readProgress(String providerMediaId) async =>
      readProgressReturn;

  @override
  Future<void> writeProgress(WatchProgressEntry progress) async {
    wasProgressWritten = true;
    writtenProgress = progress;
  }

  bool wasListWritten = false;
  MediaListEntry? writtenListEntry;

  @override
  Future<List<MediaListEntry>> readWatchlist() async => [];

  @override
  Future<void> writeWatchlistEntry(MediaListEntry entry) async {
    wasListWritten = true;
    writtenListEntry = entry;
  }
}

void main() {
  late ProviderRegistry registry;
  late DefaultAccountSyncService syncService;

  setUp(() {
    registry = ProviderRegistry();
    syncService = DefaultAccountSyncService(registry: registry);
  });

  group('DefaultAccountSyncService', () {
    test('syncProgress writes to correct provider', () async {
      final p = FakeAccountProvider(
        providerId: 'mal',
        capabilities: {ProviderCapability.progressWrite},
      );
      registry.registerAccountProvider(p);

      await syncService.syncProgress(
        const WatchProgressEntry(
          providerId: 'mal',
          providerMediaId: '42',
          episodesWatched: 5,
        ),
      );

      expect(p.wasProgressWritten, true);
      expect(p.writtenProgress!.episodesWatched, 5);
    });

    test('syncProgress skips if unauthenticated', () async {
      final p = FakeAccountProvider(
        providerId: 'mal',
        capabilities: {ProviderCapability.progressWrite},
        isAuthenticated: false,
      );
      registry.registerAccountProvider(p);

      await syncService.syncProgress(
        const WatchProgressEntry(
          providerId: 'mal',
          providerMediaId: '42',
          episodesWatched: 5,
        ),
      );

      expect(p.wasProgressWritten, false);
    });

    test('syncProgress skips if identical progress exists', () async {
      final p = FakeAccountProvider(
        providerId: 'mal',
        capabilities: {
          ProviderCapability.progressWrite,
          ProviderCapability.progressRead,
        },
      );
      p.readProgressReturn = const WatchProgressEntry(
        providerId: 'mal',
        providerMediaId: '42',
        episodesWatched: 5,
        score: 8,
      );
      registry.registerAccountProvider(p);

      await syncService.syncProgress(
        const WatchProgressEntry(
          providerId: 'mal',
          providerMediaId: '42',
          episodesWatched: 5,
          score: 8,
        ),
      );

      expect(p.wasProgressWritten, false);
    });

    test('syncWatchlistEntry writes to correct provider', () async {
      final p = FakeAccountProvider(
        providerId: 'mal',
        capabilities: {ProviderCapability.listWrite},
      );
      registry.registerAccountProvider(p);

      await syncService.syncWatchlistEntry(
        const MediaListEntry(
          providerId: 'mal',
          providerMediaId: '42',
          status: MediaListStatus.completed,
        ),
      );

      expect(p.wasListWritten, true);
      expect(p.writtenListEntry!.status, MediaListStatus.completed);
    });
  });
}
