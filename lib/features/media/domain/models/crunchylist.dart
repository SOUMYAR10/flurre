/// A single item inside a [CrunchyList].
///
/// Crunchyroll does not expose cross-provider IDs (MAL/AniList), so only
/// the Crunchyroll series ID and display title are stored here.
class CrunchyListItem {
  const CrunchyListItem({
    required this.seriesId,
    this.title,
    this.thumbnail,
    this.listOrder,
  });

  /// Crunchyroll's own series ID string.
  final String seriesId;

  /// Display title as returned by Crunchyroll.
  final String? title;

  /// Thumbnail URL, if available.
  final String? thumbnail;

  /// Position within the list (0-based), if provided.
  final int? listOrder;
}

/// A Crunchyroll user-created custom list (Crunchylist).
///
/// Crunchylists are a Premium-account feature on Crunchyroll. They do not
/// map 1:1 to any existing Flurre domain concept. This value object preserves
/// the raw Crunchyroll data so it can be displayed or imported by a future
/// Flurre playlist feature.
///
/// This is a provider-scoped value object. It must not be confused with
/// Flurre's internal library or watchlist.
class CrunchyList {
  const CrunchyList({
    required this.id,
    required this.title,
    this.items = const [],
    this.modifiedAt,
    this.total,
  });

  /// Crunchyroll's list ID (UUID string).
  final String id;

  /// User-assigned list name.
  final String title;

  /// Items in this list. May be empty if items were not fetched.
  final List<CrunchyListItem> items;

  /// When this list was last modified.
  final DateTime? modifiedAt;

  /// Total number of items in the list (may exceed [items] length if the list
  /// was not fully paginated).
  final int? total;
}
