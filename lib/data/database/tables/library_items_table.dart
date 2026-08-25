import 'package:drift/drift.dart';

/// Persists a user's library entries (watchlist, favorites).
///
/// Only the Flurre-internal [mediaId] is stored here. Full [Media]
/// data is looked up separately to avoid duplication.
@DataClassName('LibraryItemData')
class LibraryItemsTable extends Table {
  @override
  String get tableName => 'library_items';

  /// Flurre-internal media ID. One row per media item.
  TextColumn get mediaId => text()();

  /// UTC timestamp when this item was added to the library.
  DateTimeColumn get addedAt => dateTime()();

  BoolColumn get isInWatchlist =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get isFavorite =>
      boolean().withDefault(const Constant(false))();

  /// UTC timestamp of the last state change.
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {mediaId};
}
