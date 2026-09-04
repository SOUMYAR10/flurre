import 'package:drift/drift.dart';

/// Persists per-episode watch progress for resume and history features.
///
/// All timestamps are stored as UTC. Drift's [DateTimeColumn] handles
/// the conversion automatically.
@DataClassName('WatchProgressData')
class WatchProgressTable extends Table {
  @override
  String get tableName => 'watch_progress';

  /// Flurre-internal media ID.
  TextColumn get mediaId => text()();

  /// Flurre-internal episode ID.
  TextColumn get episodeId => text()();

  IntColumn get positionSeconds => integer()();
  IntColumn get durationSeconds => integer().nullable()();

  /// Serialized [WatchCompletionState] enum name.
  TextColumn get completionState => text()();

  DateTimeColumn get lastWatchedAt => dateTime()();

  /// Cached metadata for Continue Watching UI (prevents API calls).
  RealColumn get episodeNumber => real().nullable()();
  TextColumn get episodeTitle => text().nullable()();
  TextColumn get thumbnailUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {mediaId, episodeId};
}
