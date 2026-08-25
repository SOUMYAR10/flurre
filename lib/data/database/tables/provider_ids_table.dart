import 'package:drift/drift.dart';

/// Maps Flurre-internal entity IDs to provider-specific external IDs.
///
/// A single Flurre media item may have IDs from multiple providers
/// (AniList, MAL, TMDB, etc.). This table is intentionally polymorphic:
/// [entityType] distinguishes whether the [entityId] refers to a media
/// item, season, or episode.
///
/// Unique constraint: one external ID per (entityType, entityId, provider)
/// combination. Duplicate inserts via upsert replace the previous entry.
@DataClassName('ProviderIdData')
class ProviderIdsTable extends Table {
  @override
  String get tableName => 'provider_ids';

  IntColumn get rowId => integer().autoIncrement()();

  /// The kind of entity: 'media', 'season', or 'episode'.
  TextColumn get entityType => text()();

  /// Flurre-internal ID of the entity.
  TextColumn get entityId => text()();

  /// Stable provider key (e.g. 'anilist', 'mal', 'tmdb').
  TextColumn get provider => text()();

  /// The ID of the entity within the external provider's system.
  TextColumn get providerSpecificId => text()();

  /// Optional URL or reference on the provider's platform.
  TextColumn get url => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {entityType, entityId, provider},
      ];
}
