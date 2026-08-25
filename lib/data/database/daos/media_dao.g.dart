// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_dao.dart';

// ignore_for_file: type=lint
mixin _$MediaDaoMixin on DatabaseAccessor<AppDatabase> {
  $MediaCacheTableTable get mediaCacheTable => attachedDatabase.mediaCacheTable;
  $ProviderIdsTableTable get providerIdsTable =>
      attachedDatabase.providerIdsTable;
  $ArtworksTableTable get artworksTable => attachedDatabase.artworksTable;
  MediaDaoManager get managers => MediaDaoManager(this);
}

class MediaDaoManager {
  final _$MediaDaoMixin _db;
  MediaDaoManager(this._db);
  $$MediaCacheTableTableTableManager get mediaCacheTable =>
      $$MediaCacheTableTableTableManager(
        _db.attachedDatabase,
        _db.mediaCacheTable,
      );
  $$ProviderIdsTableTableTableManager get providerIdsTable =>
      $$ProviderIdsTableTableTableManager(
        _db.attachedDatabase,
        _db.providerIdsTable,
      );
  $$ArtworksTableTableTableManager get artworksTable =>
      $$ArtworksTableTableTableManager(_db.attachedDatabase, _db.artworksTable);
}
