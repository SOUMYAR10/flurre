import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/provider_preferences_table.dart';

part 'provider_preference_dao.g.dart';

/// Data-access object for persisted provider ordering preferences.
@DriftAccessor(tables: [ProviderPreferencesTable])
class ProviderPreferenceDao extends DatabaseAccessor<AppDatabase>
    with _$ProviderPreferenceDaoMixin {
  ProviderPreferenceDao(super.db);

  Future<ProviderPreferenceData?> getPreference(String feature) {
    return (select(providerPreferencesTable)
          ..where((t) => t.feature.equals(feature)))
        .getSingleOrNull();
  }

  Future<List<ProviderPreferenceData>> getAllPreferences() {
    return select(providerPreferencesTable).get();
  }

  Future<void> upsertPreference(ProviderPreferencesTableCompanion entry) {
    return into(providerPreferencesTable).insertOnConflictUpdate(entry);
  }

  Future<int> deletePreference(String feature) {
    return (delete(providerPreferencesTable)
          ..where((t) => t.feature.equals(feature)))
        .go();
  }
}
