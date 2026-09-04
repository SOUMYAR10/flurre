import '../models/crunchylist.dart';
import '../models/media_list_entry.dart';
import '../watch_progress.dart';

// ── Import options ─────────────────────────────────────────────────────────

/// Selects which categories are included in a Crunchyroll import.
class CrunchyrollImportOptions {
  const CrunchyrollImportOptions({
    this.includeHistory = true,
    this.includeWatchlist = true,
    this.includeProgress = true,
    this.includeDates = true,
    this.includeCrunchylists = true,
  });

  final bool includeHistory;
  final bool includeWatchlist;
  final bool includeProgress;
  final bool includeDates;
  final bool includeCrunchylists;

  static const all = CrunchyrollImportOptions();
}

// ── Import preview ─────────────────────────────────────────────────────────

/// A title in the import that could not be automatically matched to a
/// canonical Flurre media entry.
class CrunchyrollUnmatchedTitle {
  const CrunchyrollUnmatchedTitle({
    required this.crunchyrollSeriesId,
    required this.title,
    this.reason,
  });

  final String crunchyrollSeriesId;
  final String title;

  /// Human-readable reason the title was not matched (e.g. "No title match").
  final String? reason;
}

/// Summary of what a Crunchyroll import will include, shown to the user
/// *before* they confirm the import.
class CrunchyrollImportPreview {
  const CrunchyrollImportPreview({
    required this.totalSeries,
    required this.watchedEpisodes,
    required this.currentlyWatching,
    required this.completed,
    required this.watchlistItems,
    required this.crunchylists,
    this.unmatchedTitles = const [],
  });

  /// Total unique series found in watch history.
  final int totalSeries;

  /// Total watched-episode events found in history.
  final int watchedEpisodes;

  /// Series currently in-progress (not completed).
  final int currentlyWatching;

  /// Series considered completed.
  final int completed;

  /// Items in the Crunchyroll watchlist.
  final int watchlistItems;

  /// Number of Crunchylists found.
  final int crunchylists;

  /// Titles that could not be matched to canonical Flurre media.
  final List<CrunchyrollUnmatchedTitle> unmatchedTitles;

  int get needsReview => unmatchedTitles.length;
}

// ── Import result ──────────────────────────────────────────────────────────

class CrunchyrollImportResult {
  const CrunchyrollImportResult({
    required this.importedSeries,
    required this.importedEpisodes,
    required this.importedWatchlistItems,
    required this.importedCrunchylists,
    this.unmatchedCount = 0,
    this.errors = const [],
  });

  final int importedSeries;
  final int importedEpisodes;
  final int importedWatchlistItems;
  final int importedCrunchylists;
  final int unmatchedCount;
  final List<String> errors;

  bool get hasErrors => errors.isNotEmpty;
}

// ── Data bundle passed into the service ───────────────────────────────────

/// Raw data fetched from Crunchyroll, ready for import processing.
class CrunchyrollImportData {
  const CrunchyrollImportData({
    required this.historyEntries,
    required this.watchlistEntries,
    required this.watchProgressItems,
    required this.crunchylists,
  });

  /// One entry per series, derived from watch history.
  final List<MediaListEntry> historyEntries;

  /// Watchlist series entries.
  final List<MediaListEntry> watchlistEntries;

  /// Per-episode watch progress items.
  final List<WatchProgress> watchProgressItems;

  /// User-created Crunchylists.
  final List<CrunchyList> crunchylists;
}

// ── Service contract ───────────────────────────────────────────────────────

/// Contract for importing Crunchyroll account data into Flurre.
///
/// The two-step flow (preview → confirm → import) is intentional.
/// Connecting an account MUST NOT automatically import data.
abstract interface class CrunchyrollImportService {
  /// Fetches account data and returns a preview summary WITHOUT writing
  /// anything to the local database.
  ///
  /// May throw [NetworkError] if the Crunchyroll session is invalid.
  Future<CrunchyrollImportPreview> buildPreview();

  /// Fetches and returns the raw data bundle for inspection or passing to
  /// [importData].
  Future<CrunchyrollImportData> fetchData();

  /// Imports [data] into Flurre according to [options].
  ///
  /// - Never deletes existing local data.
  /// - Duplicate imports are idempotent (upsert semantics).
  /// - Real dates from [MediaListEntry.startedAt] / [completedAt] are
  ///   preserved; they are never replaced with [DateTime.now()].
  /// - Unmatched titles are recorded in [CrunchyrollImportResult.unmatchedCount]
  ///   and NOT silently discarded - their Crunchyroll ProviderId is written
  ///   to local storage so they can be resolved later.
  Future<CrunchyrollImportResult> importData(
    CrunchyrollImportData data, {
    CrunchyrollImportOptions options = CrunchyrollImportOptions.all,
  });

  /// Wipes all Crunchyroll-imported library items, watch progress, and canonical
  /// fallback mappings from the local database.
  Future<void> clearAllImportedData();
}
