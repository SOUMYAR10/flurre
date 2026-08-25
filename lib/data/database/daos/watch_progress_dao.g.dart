// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watch_progress_dao.dart';

// ignore_for_file: type=lint
mixin _$WatchProgressDaoMixin on DatabaseAccessor<AppDatabase> {
  $WatchProgressTableTable get watchProgressTable =>
      attachedDatabase.watchProgressTable;
  WatchProgressDaoManager get managers => WatchProgressDaoManager(this);
}

class WatchProgressDaoManager {
  final _$WatchProgressDaoMixin _db;
  WatchProgressDaoManager(this._db);
  $$WatchProgressTableTableTableManager get watchProgressTable =>
      $$WatchProgressTableTableTableManager(
        _db.attachedDatabase,
        _db.watchProgressTable,
      );
}
