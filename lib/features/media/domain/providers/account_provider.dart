import '../models/account_user.dart';
import '../models/media_list_entry.dart';
import '../models/watch_progress_entry.dart';
import 'provider_identity.dart';

/// Contract for providers with account and authentication capabilities.
///
/// THIS IS AN ARCHITECTURAL CONTRACT ONLY. Authentication implementation,
/// credential storage, and provider-specific API calls are deferred to a
/// future phase.
///
/// Important:
/// - Implementations must only use legitimately supported authentication
///   and API mechanisms provided by the external service.
/// - Credentials and tokens must never appear in domain models, logs,
///   plain-text files, or version control.
/// - Call sites MUST check [identity.supports] before invoking optional
///   capability methods.
abstract interface class AccountProvider {
  /// Identity and declared capabilities of this provider.
  ProviderIdentity get identity;

  /// Whether the user currently has an active session with this provider.
  bool get isAuthenticated;

  /// Returns the authenticated user, or null when not authenticated.
  Future<AccountUser?> get currentUser;

  /// Terminates the current session.
  ///
  /// Does not delete local data. Does not revoke server-side tokens
  /// (a separate, provider-specific operation).
  Future<void> disconnect();

  // ── Optional: listRead capability ────────────────────────────────────────

  /// Retrieves the user's watch/anime list.
  ///
  /// Requires [ProviderCapability.listRead]. Callers MUST verify this
  /// capability via [identity.supports] before calling.
  Future<List<MediaListEntry>> readWatchlist();

  // ── Optional: listWrite capability ────────────────────────────────────────

  /// Adds or updates a single entry in the user's list.
  ///
  /// Requires [ProviderCapability.listWrite].
  Future<void> writeWatchlistEntry(MediaListEntry entry);

  // ── Optional: progressRead capability ────────────────────────────────────

  /// Reads watch progress for a media item identified by its provider-specific ID.
  ///
  /// Requires [ProviderCapability.progressRead].
  Future<WatchProgressEntry?> readProgress(String providerMediaId);

  // ── Optional: progressWrite capability ────────────────────────────────────

  /// Writes watch progress for a media item.
  ///
  /// Requires [ProviderCapability.progressWrite].
  Future<void> writeProgress(WatchProgressEntry progress);
}
