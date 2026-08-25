import 'package:drift/drift.dart';

/// Records when each entity was last fetched from each provider.
///
/// The cache policy (TTL, staleness rules) is NOT implemented here.
/// This table provides only the raw timestamp needed by the future
/// repository/cache phase to decide whether to re-fetch.
///
/// Primary key: (entityType, entityId, providerId) — one record per
/// entity per provider.
@DataClassName('MetadataCacheEntryData')
class MetadataCacheEntriesTable extends Table {
  @override
  String get tableName => 'metadata_cache_entries';

  /// Entity kind: 'media', 'season', 'episode', or a logical
  /// collection key such as 'trending'.
  TextColumn get entityType => text()();

  /// Flurre-internal entity ID, or a logical collection key.
  TextColumn get entityId => text()();

  /// The provider that supplied the cached data.
  TextColumn get providerId => text()();

  /// UTC timestamp of the last successful fetch from this provider.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {entityType, entityId, providerId};
}
