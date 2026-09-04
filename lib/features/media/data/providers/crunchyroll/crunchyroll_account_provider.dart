import 'dart:convert';

import '../../../../../core/error/app_error.dart';
import '../../../../../features/media/domain/models/account_user.dart';
import '../../../../../features/media/domain/models/crunchylist.dart';
import '../../../../../features/media/domain/models/media_list_entry.dart';
import '../../../../../features/media/domain/models/watch_progress_entry.dart';
import '../../../../../features/media/domain/provider_capability.dart';
import '../../../../../features/media/domain/providers/account_provider.dart';
import '../../../../../features/media/domain/providers/provider_identity.dart';
import 'crunchyroll_auth_client.dart';
import 'crunchyroll_client.dart';
import 'crunchyroll_mapper.dart';
import 'crunchyroll_models.dart';

/// Crunchyroll account provider.
///
/// CAPABILITIES (read-only):
///   account, accountRead, listRead, progressRead
///
/// Write operations (listWrite, progressWrite) are NOT implemented.
/// The undocumented API may expose write endpoints, but they are too unstable
/// for production use.  The interface is designed so write support can be
/// added when verified.
///
/// AUTHENTICATION:
///   etp_rt cookie exchange — the only available mechanism.
///   See [CrunchyrollAuthClient] for security details.
class CrunchyrollAccountProvider implements AccountProvider {
  CrunchyrollAccountProvider({
    required CrunchyrollAuthClient authClient,
    required CrunchyrollClient apiClient,
  }) : _auth = authClient,
       _api = apiClient;

  final CrunchyrollAuthClient _auth;
  final CrunchyrollClient _api;

  // In-memory profile cache to avoid redundant network calls.
  CrunchyrollProfile? _cachedProfile;

  // ── Identity ───────────────────────────────────────────────────────────────

  static const _identity = ProviderIdentity(
    providerId: 'crunchyroll',
    displayName: 'Crunchyroll',
    capabilities: {
      ProviderCapability.account,
      ProviderCapability.accountRead,
      ProviderCapability.listRead,
      ProviderCapability.progressRead,
      // listWrite / progressWrite intentionally absent — undocumented & unstable
    },
  );

  @override
  ProviderIdentity get identity => _identity;

  // ── Auth state ─────────────────────────────────────────────────────────────

  @override
  bool get isAuthenticated => false; // synchronous stub; use [isAuthenticatedAsync]

  /// Async version for use in UI / DI wiring.
  Future<bool> get isAuthenticatedAsync => _auth.isAuthenticated;

  // ── Entry point: connect with etp_rt ──────────────────────────────────────

  /// Authenticates using the user-provided [etpRt] cookie value.
  ///
  /// The cookie is consumed once to obtain an access/refresh token pair and
  /// is never stored.  Call this from the settings UI after the user has
  /// pasted their cookie.
  Future<void> connectWithEtpRt(String etpRt) async {
    _cachedProfile = null;
    await _auth.authenticateWithEtpRt(etpRt);
  }

  // ── AccountProvider interface ──────────────────────────────────────────────

  @override
  Future<AccountUser?> get currentUser async {
    if (!await _auth.isAuthenticated) return null;
    try {
      final profile = await _fetchProfile();
      if (profile != null) return CrunchyrollMapper.toAccountUser(profile);
    } catch (_) {
      // Fall through to fallback below — ensures UI still shows connected.
    }
    // Fallback: token succeeded but profile fetch failed/empty.
    // Use persisted IDs so Settings still shows "Connected".
    final accountId = await _auth.accountId;
    final profileId = await _auth.profileId;
    final id = (accountId != null && accountId.isNotEmpty)
        ? accountId
        : (profileId != null && profileId.isNotEmpty ? profileId : 'connected');
    return AccountUser(
      providerId: 'crunchyroll',
      userId: id,
      displayName: 'Crunchyroll User',
    );
  }

  @override
  Future<void> disconnect() async {
    _cachedProfile = null;
    await _auth.disconnect();
  }

  // ── List / watchlist ───────────────────────────────────────────────────────

  @override
  Future<List<MediaListEntry>> readWatchlist() async {
    final accountId = await _requireAccountId();
    final items = await _api.getAllWatchlist(accountId);
    return items.map(CrunchyrollMapper.watchlistItemToListEntry).toList();
  }

  /// Returns a [MediaListEntry] per series derived from full watch history.
  ///
  /// This is a Crunchyroll-specific extension of the provider contract and
  /// returns richer data than [readWatchlist] (dates, episodes watched, etc.).
  Future<List<MediaListEntry>> readHistoryAsListEntries() async {
    final accountId = await _requireAccountId();
    final allItems = await _api.getAllWatchHistory(accountId);
    final grouped = CrunchyrollMapper.groupHistoryBySeries(allItems);
    return grouped.entries
        .map(
          (e) => CrunchyrollMapper.historyToListEntry(
            seriesId: e.key,
            seriesTitle: e.value.firstOrNull?.seriesTitle,
            episodes: e.value,
          ),
        )
        .toList();
  }

  /// Returns ALL raw watch history items, in most-recent-first order.
  Future<List<CrunchyrollHistoryItem>> readRawHistory() async {
    final accountId = await _requireAccountId();
    return _api.getAllWatchHistory(accountId);
  }

  // ── Crunchylists ───────────────────────────────────────────────────────────

  /// Returns the user's Crunchylists (custom lists).
  ///
  /// NOTE: Crunchylists are a Premium-account feature. Non-Premium accounts
  /// will receive an empty list.  Uses an undocumented endpoint.
  Future<List<CrunchyList>> readCrunchylists() async {
    final accountId = await _requireAccountId();
    final summaries = await _api.getAllLists(accountId);
    final lists = <CrunchyList>[];
    for (final summary in summaries) {
      final itemDtos = await _api.getListItems(accountId, summary.listId);
      lists.add(CrunchyrollMapper.toCrunchyList(summary, itemDtos));
    }
    return lists;
  }

  // ── AccountProvider stubs (write — not supported) ─────────────────────────

  @override
  Future<void> writeWatchlistEntry(MediaListEntry entry) async {
    // Write operations are not implemented. The undocumented Crunchyroll API
    // may expose write endpoints but they are too unstable for production use.
    throw UnsupportedError(
      'CrunchyrollAccountProvider does not support writing '
      'watchlist entries (undocumented endpoint, not yet verified).',
    );
  }

  @override
  Future<WatchProgressEntry?> readProgress(String providerMediaId) async {
    // Per-series progress summary derived from history.
    final accountId = await _requireAccountId();
    final allItems = await _api.getAllWatchHistory(accountId);
    final grouped = CrunchyrollMapper.groupHistoryBySeries(allItems);
    final episodes = grouped[providerMediaId] ?? [];
    if (episodes.isEmpty) return null;
    final fullyWatched = episodes.where((e) => e.fullyWatched).length;
    final latest = episodes
        .map((e) => e.lastModified)
        .whereType<DateTime>()
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    return WatchProgressEntry(
      providerId: 'crunchyroll',
      providerMediaId: providerMediaId,
      episodesWatched: fullyWatched,
      updatedAt: latest,
    );
  }

  @override
  Future<void> writeProgress(WatchProgressEntry progress) async {
    throw UnsupportedError(
      'CrunchyrollAccountProvider does not support writing '
      'watch progress (undocumented endpoint, not yet verified).',
    );
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  Future<CrunchyrollProfile?> _fetchProfile() async {
    if (_cachedProfile != null) return _cachedProfile;
    try {
      final profile = await _api.getProfile();
      _cachedProfile = profile;
      return profile;
    } catch (_) {
      return null;
    }
  }

  Future<String> _requireAccountId() async {
    // 1. Try persisted value from auth exchange (fastest).
    final stored = await _auth.accountId;
    if (stored != null && stored.isNotEmpty) return stored;

    // 2. Extract from JWT access token (guaranteed to be present).
    try {
      final token = await _auth.getValidAccessToken();
      final parts = token.split('.');
      if (parts.length >= 2) {
        final payload = jsonDecode(
          utf8.decode(base64Url.decode(base64.normalize(parts[1]))),
        );
        if (payload is Map && payload['account_id'] != null) {
          final jwtAccountId = payload['account_id'].toString();
          if (jwtAccountId.isNotEmpty) return jwtAccountId;
        }
      }
    } catch (_) {
      // Ignore JWT decode errors and fall through.
    }

    // 3. Fetch via profile endpoint.
    final profile = await _fetchProfile();
    if (profile != null && profile.accountId.isNotEmpty) {
      return profile.accountId;
    }

    // 4. Fallback to /accounts/v1/me directly if profile didn't have it.
    final directId = await _api.getAccountId();
    if (directId != null && directId.isNotEmpty) {
      return directId;
    }

    throw const NetworkError(
      'Crunchyroll account ID is unavailable. Please reconnect.',
    );
  }
}
