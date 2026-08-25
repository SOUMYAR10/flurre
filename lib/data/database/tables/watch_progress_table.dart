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

  @override
  Set<Column> get primaryKey => {mediaId, episodeId};
}
