import '../media.dart';

/// Architectural contract for the data that populates the Home screen.
///
/// THIS IS AN INTERFACE ONLY for this phase. The Home screen continues to
/// use [HomeMockData] until provider architecture is approved and a real
/// implementation is wired up in a future task.
///
/// Conceptual future flow:
///
/// Home screen
///   ↓
/// [HomeRepository]
///   ↓
/// [MetadataRepository] / [RecommendationRepository]
///   ↓
/// [MetadataResolver]
///   ↓
/// Cache
///   ↓
/// Canonical [Media]
///   ↓
/// UI
abstract interface class HomeRepository {
  /// Returns the featured/hero items for the banner section.
  Future<List<Media>> getFeatured();

  /// Returns titles the user is currently watching, with progress data
  /// available through the separate watch-history layer.
  Future<List<Media>> getContinueWatching();

  /// Returns the user's saved watchlist titles.
  Future<List<Media>> getWatchlist();

  /// Returns recently watched titles in reverse-chronological order.
  Future<List<Media>> getRecentlyWatched();

  /// Returns discovery / browse titles.
  Future<List<Media>> getDiscover();
}
