import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/library_items_table.dart';

part 'library_dao.g.dart';

/// Data-access object for the user's library (watchlist + favorites).
@DriftAccessor(tables: [LibraryItemsTable])
class LibraryDao extends DatabaseAccessor<AppDatabase>
    with _$LibraryDaoMixin {
  LibraryDao(super.db);

  Future<LibraryItemData?> getLibraryItem(String mediaId) {
    return (select(libraryItemsTable)
          ..where((t) => t.mediaId.equals(mediaId)))
        .getSingleOrNull();
  }

  Future<List<LibraryItemData>> getAllLibraryItems({int? limit, int? offset}) {
    final query = select(libraryItemsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.addedAt)]);
    if (limit != null) {
      query.limit(limit, offset: offset);
    }
    return query.get();
  }

  Future<List<LibraryItemData>> getWatchlist() {
    return (select(libraryItemsTable)
          ..where((t) => t.isInWatchlist.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.addedAt)]))
        .get();
  }

  Future<List<LibraryItemData>> getFavorites() {
    return (select(libraryItemsTable)
          ..where((t) => t.isFavorite.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.addedAt)]))
        .get();
  }

  Future<void> upsertLibraryItem(LibraryItemsTableCompanion entry) {
    return into(libraryItemsTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteLibraryItem(String mediaId) {
    return (delete(libraryItemsTable)
          ..where((t) => t.mediaId.equals(mediaId)))
        .go();
  }
}
