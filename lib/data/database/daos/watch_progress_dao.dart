import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/watch_progress_table.dart';

part 'watch_progress_dao.g.dart';

/// Data-access object for episode watch progress.
@DriftAccessor(tables: [WatchProgressTable])
class WatchProgressDao extends DatabaseAccessor<AppDatabase>
    with _$WatchProgressDaoMixin {
  WatchProgressDao(super.db);

  Future<WatchProgressData?> getProgress({
    required String mediaId,
    required String episodeId,
  }) {
    return (select(watchProgressTable)..where(
          (t) => t.mediaId.equals(mediaId) & t.episodeId.equals(episodeId),
        ))
        .getSingleOrNull();
  }

  Future<List<WatchProgressData>> getAllProgressForMedia(String mediaId) {
    return (select(watchProgressTable)
          ..where((t) => t.mediaId.equals(mediaId))
          ..orderBy([(t) => OrderingTerm.desc(t.lastWatchedAt)]))
        .get();
  }

  /// Returns the most recently watched episodes across all media.
  Future<List<WatchProgressData>> getRecentlyWatched({int limit = 50}) {
    return (select(watchProgressTable)
          ..orderBy([(t) => OrderingTerm.desc(t.lastWatchedAt)])
          ..limit(limit))
        .get();
  }

  /// Returns the most recent watch progress for unique media, paginated.
  Future<List<WatchProgressData>> getRecentUniqueMediaProgress({
    int limit = 30,
    int offset = 0,
  }) async {
    final query = customSelect(
      '''
        SELECT wp.* 
        FROM watch_progress wp
        INNER JOIN (
          SELECT media_id, MAX(last_watched_at) as max_watched
          FROM watch_progress
          GROUP BY media_id
        ) grouped ON wp.media_id = grouped.media_id AND wp.last_watched_at = grouped.max_watched
        ORDER BY wp.last_watched_at DESC
        LIMIT ? OFFSET ?
      ''',
      variables: [Variable.withInt(limit), Variable.withInt(offset)],
      readsFrom: {watchProgressTable},
    );
    return query.map((row) => watchProgressTable.map(row.data)).get();
  }

  /// Returns recent progress specifically for "Continue Watching" (excludes completed items).
  Future<List<WatchProgressData>> getContinueWatchingProgress({
    int limit = 30,
    int offset = 0,
  }) async {
    final query = customSelect(
      '''
        SELECT wp.* 
        FROM watch_progress wp
        INNER JOIN (
          SELECT media_id, MAX(last_watched_at) as max_watched
          FROM watch_progress
          WHERE completion_state != 'completed' AND completion_state != 'WatchCompletionState.completed'
          GROUP BY media_id
        ) grouped ON wp.media_id = grouped.media_id AND wp.last_watched_at = grouped.max_watched
        ORDER BY wp.last_watched_at DESC
        LIMIT ? OFFSET ?
      ''',
      variables: [Variable.withInt(limit), Variable.withInt(offset)],
      readsFrom: {watchProgressTable},
    );
    return query.map((row) => watchProgressTable.map(row.data)).get();
  }

  Future<void> upsertProgress(WatchProgressTableCompanion entry) {
    return into(watchProgressTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteProgress({
    required String mediaId,
    required String episodeId,
  }) {
    return (delete(watchProgressTable)..where(
          (t) => t.mediaId.equals(mediaId) & t.episodeId.equals(episodeId),
        ))
        .go();
  }

  Future<int> deleteAllProgressForMedia(String mediaId) {
    return (delete(
      watchProgressTable,
    )..where((t) => t.mediaId.equals(mediaId))).go();
  }
}
