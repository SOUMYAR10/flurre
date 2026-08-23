/// An immutable record of a media item in the user's library.
///
/// Holds only the [mediaId] reference; the full [Media] object is looked
/// up separately to avoid duplication and keep the library store lean.
class LibraryItem {
  const LibraryItem({
    required this.mediaId,
    required this.addedAt,
    this.isInWatchlist = false,
    this.isFavorite = false,
  });

  /// Flurre-internal identifier for the associated media item.
  final String mediaId;

  /// When this item was added to the library.
  final DateTime addedAt;

  /// Whether the item is in the user's active watchlist.
  final bool isInWatchlist;

  /// Whether the item is marked as a favorite.
  final bool isFavorite;
}
