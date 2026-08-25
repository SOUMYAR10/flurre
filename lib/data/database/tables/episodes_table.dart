import 'package:drift/drift.dart';

/// Persists episode metadata for a media title.
///
/// IMPORTANT: This table intentionally contains NO playback URLs.
/// Playback source resolution is a separate concern handled by the
/// source-provider layer at runtime.
///
/// Thumbnail is stored inline since each episode has at most one.
/// Episode provider IDs are in [ProviderIdsTable] (entityType = 'episode').
@DataClassName('EpisodeData')
class EpisodesTable extends Table {
  @override
  String get tableName => 'episodes';

  /// Stable Flurre-internal episode identifier.
  TextColumn get id => text()();

  /// Parent media Flurre-internal ID.
  TextColumn get mediaId => text()();

  /// Parent season Flurre-internal ID. Null for season-less series.
  TextColumn get seasonId => text().nullable()();

  /// 1-based episode number within its season or series.
  IntColumn get episodeNumber => integer()();

  TextColumn get title => text().nullable()();
  TextColumn get description => text().nullable()();

  // ── Thumbnail (inline, single per episode) ────────────────────────────────
  TextColumn get thumbnailSource => text().nullable()();

  /// Serialized [ArtworkType] enum name.
  TextColumn get thumbnailType => text().nullable()();
  IntColumn get thumbnailWidth => integer().nullable()();
  IntColumn get thumbnailHeight => integer().nullable()();
  TextColumn get thumbnailProviderHint => text().nullable()();

  IntColumn get durationSeconds => integer().nullable()();

  /// Original air/release date stored as UTC.
  DateTimeColumn get airDate => dateTime().nullable()();

  DateTimeColumn get cachedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
