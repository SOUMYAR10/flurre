import '../models/media_list_entry.dart';
import '../models/watch_progress_entry.dart';
import '../provider_capability.dart';
import '../providers/account_provider.dart';

/// Contract for synchronising local Flurre state to external account providers.
///
/// THIS IS AN ARCHITECTURAL CONTRACT ONLY. Actual synchronisation, API
/// calls, and credential handling are deferred to future phases.
///
/// Conceptual flow:
///
/// Flurre playback completed
///       ↓
/// [WatchProgressEntry] updated locally
///       ↓
/// [AccountSyncService.syncProgress]
///       ├── AniList progress write (if connected + progressWrite capable)
///       └── MyAnimeList progress write (if connected + progressWrite capable)
abstract interface class AccountSyncService {
  /// All account providers that are currently connected (authenticated).
  List<AccountProvider> get connectedProviders;

  /// Synchronises watch progress to all capable connected providers.
  ///
  /// Providers without [ProviderCapability.progressWrite] are skipped.
  /// Individual provider failures must not abort the entire sync.
  Future<void> syncProgress(WatchProgressEntry progress);

  /// Synchronises a watchlist entry to all capable connected providers.
  ///
  /// Providers without [ProviderCapability.listWrite] are skipped.
  Future<void> syncWatchlistEntry(MediaListEntry entry);

  /// Triggers a full sync of all local data to all capable connected providers.
  ///
  /// Implementation should be idempotent.
  Future<void> syncAll();
}
