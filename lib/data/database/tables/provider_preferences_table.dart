import 'package:drift/drift.dart';

/// Persists preferred provider ordering for a given feature context.
///
/// Secondary and fallback provider lists are stored as JSON arrays
/// since SQLite has no native array type.
///
/// No settings UI is built in this phase. This table exists so the
/// preference infrastructure is migration-safe when the UI arrives.
@DataClassName('ProviderPreferenceData')
class ProviderPreferencesTable extends Table {
  @override
  String get tableName => 'provider_preferences';

  /// Feature context key, e.g. 'search', 'metadata', 'recommendations'.
  /// One row per feature. Acts as the primary key.
  TextColumn get feature => text()();

  TextColumn get primaryProviderId => text()();

  /// JSON-encoded ordered list of secondary provider IDs.
  TextColumn get secondaryProviderIds =>
      text().withDefault(const Constant('[]'))();

  /// JSON-encoded ordered list of fallback provider IDs.
  TextColumn get fallbackProviderIds =>
      text().withDefault(const Constant('[]'))();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {feature};
}
