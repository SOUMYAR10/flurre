import 'package:drift/drift.dart';

import 'playlists_table.dart';
import 'media_cache_table.dart';

/// Represents an item (Media) belonging to a playlist.
@DataClassName('PlaylistItemData')
class PlaylistItemsTable extends Table {
  @override
  String get tableName => 'playlist_items';

  /// Auto-incrementing primary key for the many-to-many relationship.
  IntColumn get id => integer().autoIncrement()();

  /// Reference to the playlist.
  TextColumn get playlistId =>
      text().references(PlaylistsTable, #id, onDelete: KeyAction.cascade)();

  /// Reference to the canonical media.
  TextColumn get mediaId =>
      text().references(MediaCacheTable, #id, onDelete: KeyAction.cascade)();

  /// 0-indexed position within the playlist, if ordered.
  IntColumn get position => integer()();

  /// When this item was added or synced.
  DateTimeColumn get addedAt => dateTime()();
}
