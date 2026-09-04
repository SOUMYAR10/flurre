// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist_dao.dart';

// ignore_for_file: type=lint
mixin _$PlaylistDaoMixin on DatabaseAccessor<AppDatabase> {
  $PlaylistsTableTable get playlistsTable => attachedDatabase.playlistsTable;
  $PlaylistItemsTableTable get playlistItemsTable =>
      attachedDatabase.playlistItemsTable;
  $MediaCacheTableTable get mediaCacheTable => attachedDatabase.mediaCacheTable;
  PlaylistDaoManager get managers => PlaylistDaoManager(this);
}

class PlaylistDaoManager {
  final _$PlaylistDaoMixin _db;
  PlaylistDaoManager(this._db);
  $$PlaylistsTableTableTableManager get playlistsTable =>
      $$PlaylistsTableTableTableManager(
        _db.attachedDatabase,
        _db.playlistsTable,
      );
  $$PlaylistItemsTableTableTableManager get playlistItemsTable =>
      $$PlaylistItemsTableTableTableManager(
        _db.attachedDatabase,
        _db.playlistItemsTable,
      );
  $$MediaCacheTableTableTableManager get mediaCacheTable =>
      $$MediaCacheTableTableTableManager(
        _db.attachedDatabase,
        _db.mediaCacheTable,
      );
}
