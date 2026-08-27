import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/artworks_table.dart';
import '../tables/media_cache_table.dart';
import '../tables/provider_ids_table.dart';

part 'media_dao.g.dart';

/// Data-access object for media metadata, provider IDs, and artworks.
///
/// Returns raw Drift row types. Callers use [MediaMapper] to convert
/// to and from domain models.
@DriftAccessor(tables: [MediaCacheTable, ProviderIdsTable, ArtworksTable])
class MediaDao extends DatabaseAccessor<AppDatabase> with _$MediaDaoMixin {
  MediaDao(super.db);

  // ── Media ─────────────────────────────────────────────────────────────────

  Future<MediaCacheData?> getMediaById(String id) {
    return (select(mediaCacheTable)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<MediaCacheData>> getAllMedia() {
    return select(mediaCacheTable).get();
  }

  Future<void> upsertMedia(MediaCacheTableCompanion entry) {
    return into(mediaCacheTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteMediaById(String id) {
    return (delete(mediaCacheTable)..where((t) => t.id.equals(id))).go();
  }

  // ── Provider IDs ──────────────────────────────────────────────────────────

  /// Returns the canonical entity ID for a specific provider ID, if one exists.
  Future<String?> getCanonicalId(String provider, String providerSpecificId) async {
    final query = select(providerIdsTable)
      ..where((t) => t.entityType.equals('media') & t.provider.equals(provider) & t.providerSpecificId.equals(providerSpecificId));
    final result = await query.getSingleOrNull();
    return result?.entityId;
  }

  /// Returns all external provider IDs for the given entity.
  ///
  /// [entityType] must be 'media', 'season', or 'episode'.
  Future<List<ProviderIdData>> getProviderIdsForEntity({
    required String entityType,
    required String entityId,
  }) {
    return (select(providerIdsTable)
          ..where(
            (t) =>
                t.entityType.equals(entityType) &
                t.entityId.equals(entityId),
          ))
        .get();
  }

  Future<void> upsertProviderId(ProviderIdsTableCompanion entry) {
    return into(providerIdsTable).insert(
      entry,
      onConflict: DoUpdate(
        (_) => entry,
        target: [
          providerIdsTable.entityType,
          providerIdsTable.entityId,
          providerIdsTable.provider,
        ],
      ),
    );
  }

  Future<int> deleteProviderIdsForEntity({
    required String entityType,
    required String entityId,
  }) {
    return (delete(providerIdsTable)
          ..where(
            (t) =>
                t.entityType.equals(entityType) &
                t.entityId.equals(entityId),
          ))
        .go();
  }

  // ── Artworks ──────────────────────────────────────────────────────────────

  Future<List<ArtworkData>> getArtworksForMedia(String mediaId) {
    return (select(artworksTable)
          ..where((t) => t.mediaId.equals(mediaId)))
        .get();
  }

  Future<int> insertArtwork(ArtworksTableCompanion entry) {
    return into(artworksTable).insert(entry);
  }

  Future<int> deleteArtworksForMedia(String mediaId) {
    return (delete(artworksTable)..where((t) => t.mediaId.equals(mediaId)))
        .go();
  }

  /// Atomically replaces all artworks for [mediaId].
  Future<void> replaceArtworksForMedia(
    String mediaId,
    List<ArtworksTableCompanion> entries,
  ) {
    return transaction(() async {
      await deleteArtworksForMedia(mediaId);
      for (final entry in entries) {
        await insertArtwork(entry);
      }
    });
  }
}
