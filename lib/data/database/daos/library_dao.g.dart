// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_dao.dart';

// ignore_for_file: type=lint
mixin _$LibraryDaoMixin on DatabaseAccessor<AppDatabase> {
  $LibraryItemsTableTable get libraryItemsTable =>
      attachedDatabase.libraryItemsTable;
  LibraryDaoManager get managers => LibraryDaoManager(this);
}

class LibraryDaoManager {
  final _$LibraryDaoMixin _db;
  LibraryDaoManager(this._db);
  $$LibraryItemsTableTableTableManager get libraryItemsTable =>
      $$LibraryItemsTableTableTableManager(
        _db.attachedDatabase,
        _db.libraryItemsTable,
      );
}
