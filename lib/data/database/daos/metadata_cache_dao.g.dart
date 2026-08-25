// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'metadata_cache_dao.dart';

// ignore_for_file: type=lint
mixin _$MetadataCacheDaoMixin on DatabaseAccessor<AppDatabase> {
  $MetadataCacheEntriesTableTable get metadataCacheEntriesTable =>
      attachedDatabase.metadataCacheEntriesTable;
  MetadataCacheDaoManager get managers => MetadataCacheDaoManager(this);
}

class MetadataCacheDaoManager {
  final _$MetadataCacheDaoMixin _db;
  MetadataCacheDaoManager(this._db);
  $$MetadataCacheEntriesTableTableTableManager get metadataCacheEntriesTable =>
      $$MetadataCacheEntriesTableTableTableManager(
        _db.attachedDatabase,
        _db.metadataCacheEntriesTable,
      );
}
