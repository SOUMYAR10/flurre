import '../../domain/models/media_list_entry.dart';
import '../../domain/models/watch_progress_entry.dart';
import '../../domain/provider_capability.dart';
import '../../domain/providers/account_provider.dart';
import '../../domain/services/account_sync_service.dart';
import '../../domain/services/provider_registry.dart';

class DefaultAccountSyncService implements AccountSyncService {
  const DefaultAccountSyncService({required this.registry});

  final ProviderRegistry registry;

  @override
  List<AccountProvider> get connectedProviders {
    return registry.accountProviders.where((p) => p.isAuthenticated).toList();
  }

  @override
  Future<void> syncProgress(WatchProgressEntry progress) async {
    final capableProviders = connectedProviders.where(
      (p) => p.identity.capabilities.contains(ProviderCapability.progressWrite),
    );

    for (final provider in capableProviders) {
      if (progress.providerId == provider.identity.providerId) {
        try {
          // Optimization: check existing progress to prevent duplicate writes
          if (provider.identity.capabilities.contains(
            ProviderCapability.progressRead,
          )) {
            final currentProgress = await provider.readProgress(
              progress.providerMediaId,
            );
            if (currentProgress != null &&
                currentProgress.episodesWatched == progress.episodesWatched) {
              if (currentProgress.score == progress.score) {
                // Ignore identical progress
                continue;
              }
            }
          }
          await provider.writeProgress(progress);
        } catch (_) {
          // Individual provider failure must not abort sync
        }
      }
    }
  }

  @override
  Future<void> syncWatchlistEntry(MediaListEntry entry) async {
    final capableProviders = connectedProviders.where(
      (p) => p.identity.capabilities.contains(ProviderCapability.listWrite),
    );

    for (final provider in capableProviders) {
      if (entry.providerId == provider.identity.providerId) {
        try {
          await provider.writeWatchlistEntry(entry);
        } catch (_) {
          // Ignore
        }
      }
    }
  }

  @override
  Future<void> syncAll() async {
    // Basic implementation
  }
}
