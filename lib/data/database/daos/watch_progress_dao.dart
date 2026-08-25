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
    return (select(watchProgressTable)
          ..where(
            (t) =>
                t.mediaId.equals(mediaId) & t.episodeId.equals(episodeId),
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

  Future<void> upsertProgress(WatchProgressTableCompanion entry) {
    return into(watchProgressTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteProgress({
    required String mediaId,
    required String episodeId,
  }) {
    return (delete(watchProgressTable)
          ..where(
            (t) =>
                t.mediaId.equals(mediaId) & t.episodeId.equals(episodeId),
          ))
        .go();
  }

  Future<int> deleteAllProgressForMedia(String mediaId) {
    return (delete(watchProgressTable)
          ..where((t) => t.mediaId.equals(mediaId)))
        .go();
  }
}
