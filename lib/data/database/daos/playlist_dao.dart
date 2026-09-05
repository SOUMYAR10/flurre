import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/playlists_table.dart';
import '../tables/playlist_items_table.dart';
import '../tables/media_cache_table.dart';

part 'playlist_dao.g.dart';

class PlaylistWithItems {
  const PlaylistWithItems({required this.playlist, required this.items});

  final PlaylistData playlist;
  final List<MediaCacheData>
  items; // Will map to Media domain object in repository
}

@DriftAccessor(tables: [PlaylistsTable, PlaylistItemsTable, MediaCacheTable])
class PlaylistDao extends DatabaseAccessor<AppDatabase>
    with _$PlaylistDaoMixin {
  PlaylistDao(super.db);

  Future<List<PlaylistData>> getAllPlaylists() {
    return select(playlistsTable).get();
  }

  Future<void> upsertPlaylist(PlaylistsTableCompanion playlist) {
    return into(playlistsTable).insertOnConflictUpdate(playlist);
  }

  Future<void> upsertPlaylistItem(PlaylistItemsTableCompanion item) async {
    // Delete existing item for the same media in the same playlist to avoid duplicates
    // since we don't have a unique constraint on (playlistId, mediaId) as the primary key is an auto-increment id.
    // Or we could use a custom insert statement.
    await (delete(playlistItemsTable)..where(
          (t) =>
              t.playlistId.equals(item.playlistId.value) &
              t.mediaId.equals(item.mediaId.value),
        ))
        .go();

    await into(playlistItemsTable).insert(item);
  }

  Future<void> deletePlaylist(String id) {
    return (delete(playlistsTable)..where((t) => t.id.equals(id))).go();
  }

  Future<List<PlaylistWithItems>> getPlaylistsWithMedia() async {
    final lists = await select(playlistsTable).get();

    final result = <PlaylistWithItems>[];
    for (final list in lists) {
      final itemsQuery = select(playlistItemsTable).join([
        leftOuterJoin(
          mediaCacheTable,
          mediaCacheTable.id.equalsExp(playlistItemsTable.mediaId),
        ),
      ])..where(playlistItemsTable.playlistId.equals(list.id));

      final rows = await itemsQuery.get();
      final items = rows.map((r) => r.readTable(mediaCacheTable)).toList();

      result.add(PlaylistWithItems(playlist: list, items: items));
    }

    return result;
  }
}
