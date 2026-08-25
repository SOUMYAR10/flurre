import 'package:drift/drift.dart' show Value;

import '../app_database.dart';
import '../../../features/media/domain/watch_progress.dart';

/// Maps between the [WatchProgress] domain model and Drift database row types.
abstract final class WatchProgressMapper {
  // ── To domain ─────────────────────────────────────────────────────────────

  static WatchProgress toDomain(WatchProgressData data) {
    return WatchProgress(
      mediaId: data.mediaId,
      episodeId: data.episodeId,
      positionSeconds: data.positionSeconds,
      durationSeconds: data.durationSeconds,
      completionState: _decodeState(data.completionState),
      lastWatchedAt: data.lastWatchedAt,
    );
  }

  // ── To database ───────────────────────────────────────────────────────────

  static WatchProgressTableCompanion toRow(WatchProgress progress) {
    return WatchProgressTableCompanion.insert(
      mediaId: progress.mediaId,
      episodeId: progress.episodeId,
      positionSeconds: progress.positionSeconds,
      durationSeconds: Value(progress.durationSeconds),
      completionState: progress.completionState.name,
      lastWatchedAt: progress.lastWatchedAt.toUtc(),
    );
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  static WatchCompletionState _decodeState(String value) {
    return WatchCompletionState.values.firstWhere(
      (s) => s.name == value,
      orElse: () => WatchCompletionState.notStarted,
    );
  }
}
