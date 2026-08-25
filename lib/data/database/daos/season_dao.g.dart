// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'season_dao.dart';

// ignore_for_file: type=lint
mixin _$SeasonDaoMixin on DatabaseAccessor<AppDatabase> {
  $SeasonsTableTable get seasonsTable => attachedDatabase.seasonsTable;
  $EpisodesTableTable get episodesTable => attachedDatabase.episodesTable;
  SeasonDaoManager get managers => SeasonDaoManager(this);
}

class SeasonDaoManager {
  final _$SeasonDaoMixin _db;
  SeasonDaoManager(this._db);
  $$SeasonsTableTableTableManager get seasonsTable =>
      $$SeasonsTableTableTableManager(_db.attachedDatabase, _db.seasonsTable);
  $$EpisodesTableTableTableManager get episodesTable =>
      $$EpisodesTableTableTableManager(_db.attachedDatabase, _db.episodesTable);
}
