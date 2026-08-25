// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_preference_dao.dart';

// ignore_for_file: type=lint
mixin _$ProviderPreferenceDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProviderPreferencesTableTable get providerPreferencesTable =>
      attachedDatabase.providerPreferencesTable;
  ProviderPreferenceDaoManager get managers =>
      ProviderPreferenceDaoManager(this);
}

class ProviderPreferenceDaoManager {
  final _$ProviderPreferenceDaoMixin _db;
  ProviderPreferenceDaoManager(this._db);
  $$ProviderPreferencesTableTableTableManager get providerPreferencesTable =>
      $$ProviderPreferencesTableTableTableManager(
        _db.attachedDatabase,
        _db.providerPreferencesTable,
      );
}
