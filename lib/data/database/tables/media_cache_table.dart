import 'package:drift/drift.dart';

/// Persists normalized media metadata for caching.
///
/// Provider-specific fields are NOT stored here; they belong in
/// [ProviderIdsTable] and [ArtworksTable].
@DataClassName('MediaCacheData')
class MediaCacheTable extends Table {
  @override
  String get tableName => 'media_cache';

  /// Stable Flurre-internal identifier. Never changes after assignment.
  TextColumn get id => text()();

  TextColumn get title => text()();

  /// JSON-encoded list of alternate title strings.
  TextColumn get alternateTitles =>
      text().withDefault(const Constant('[]'))();

  TextColumn get description => text().nullable()();

  /// JSON-encoded list of genre strings.
  TextColumn get genres => text().withDefault(const Constant('[]'))();

  IntColumn get releaseYear => integer().nullable()();

  /// Serialized [MediaStatus] enum name (e.g. 'ongoing', 'completed').
  TextColumn get status => text().nullable()();

  // ── Rating (stored inline as a value object) ──────────────────────────────
  RealColumn get ratingValue => real().nullable()();
  RealColumn get ratingScale => real().nullable()();

  /// Explicitly stored normalized 0–10 value, when the provider supplies it.
  RealColumn get ratingNormalizedValue => real().nullable()();
  TextColumn get ratingSource => text().nullable()();

  IntColumn get totalEpisodeCount => integer().nullable()();

  // ── Cache timestamps ──────────────────────────────────────────────────────
  DateTimeColumn get cachedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
