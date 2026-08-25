import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/metadata_cache_entries_table.dart';

part 'metadata_cache_dao.g.dart';

/// Data-access object for cache-freshness tracking.
///
/// Stores when each entity was last fetched from each provider.
/// The cache policy (TTL decisions) is determined by the caller.
@DriftAccessor(tables: [MetadataCacheEntriesTable])
class MetadataCacheDao extends DatabaseAccessor<AppDatabase>
    with _$MetadataCacheDaoMixin {
  MetadataCacheDao(super.db);

  Future<MetadataCacheEntryData?> getCacheEntry({
    required String entityType,
    required String entityId,
    required String providerId,
  }) {
    return (select(metadataCacheEntriesTable)
          ..where(
            (t) =>
                t.entityType.equals(entityType) &
                t.entityId.equals(entityId) &
                t.providerId.equals(providerId),
          ))
        .getSingleOrNull();
  }

  Future<List<MetadataCacheEntryData>> getCacheEntriesForEntity({
    required String entityType,
    required String entityId,
  }) {
    return (select(metadataCacheEntriesTable)
          ..where(
            (t) =>
                t.entityType.equals(entityType) &
                t.entityId.equals(entityId),
          ))
        .get();
  }

  Future<void> upsertCacheEntry(MetadataCacheEntriesTableCompanion entry) {
    return into(metadataCacheEntriesTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteCacheEntry({
    required String entityType,
    required String entityId,
    required String providerId,
  }) {
    return (delete(metadataCacheEntriesTable)
          ..where(
            (t) =>
                t.entityType.equals(entityType) &
                t.entityId.equals(entityId) &
                t.providerId.equals(providerId),
          ))
        .go();
  }

  Future<int> deleteCacheEntriesForEntity({
    required String entityType,
    required String entityId,
  }) {
    return (delete(metadataCacheEntriesTable)
          ..where(
            (t) =>
                t.entityType.equals(entityType) &
                t.entityId.equals(entityId),
          ))
        .go();
  }
}
