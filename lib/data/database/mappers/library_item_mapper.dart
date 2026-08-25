import 'package:drift/drift.dart' show Value;

import '../app_database.dart';
import '../../../features/media/domain/library_item.dart';

/// Maps between the [LibraryItem] domain model and Drift database row types.
abstract final class LibraryItemMapper {
  // ── To domain ─────────────────────────────────────────────────────────────

  static LibraryItem toDomain(LibraryItemData data) {
    return LibraryItem(
      mediaId: data.mediaId,
      addedAt: data.addedAt,
      isInWatchlist: data.isInWatchlist,
      isFavorite: data.isFavorite,
    );
  }

  // ── To database ───────────────────────────────────────────────────────────

  /// [updatedAt] defaults to [DateTime.now] when not provided.
  static LibraryItemsTableCompanion toRow({
    required LibraryItem item,
    DateTime? updatedAt,
  }) {
    return LibraryItemsTableCompanion.insert(
      mediaId: item.mediaId,
      addedAt: item.addedAt.toUtc(),
      isInWatchlist: Value(item.isInWatchlist),
      isFavorite: Value(item.isFavorite),
      updatedAt: (updatedAt ?? DateTime.now()).toUtc(),
    );
  }
}
