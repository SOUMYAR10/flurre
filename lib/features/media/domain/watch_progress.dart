/// The completion state of a watch session for an episode.
enum WatchCompletionState {
  /// Playback has not yet started.
  notStarted,

  /// Playback has started but not finished.
  inProgress,

  /// Watched to completion.
  completed,
}

/// Immutable record of watch progress for a specific episode.
///
/// Designed to support resume-position logic without depending on any
/// media player implementation.
class WatchProgress {
  const WatchProgress({
    required this.mediaId,
    required this.episodeId,
    required this.positionSeconds,
    this.durationSeconds,
    required this.completionState,
    required this.lastWatchedAt,
    this.episodeNumber,
    this.episodeTitle,
    this.thumbnailUrl,
  });

  /// Parent media identifier.
  final String mediaId;

  /// Episode identifier.
  final String episodeId;

  /// Playback position in seconds.
  final int positionSeconds;

  /// Total episode duration in seconds, when known.
  final int? durationSeconds;

  final WatchCompletionState completionState;

  /// Timestamp of the most recent watch event.
  final DateTime lastWatchedAt;

  final num? episodeNumber;
  final String? episodeTitle;
  final String? thumbnailUrl;

  // ── Computed ─────────────────────────────────────────────────────────────

  /// Whether this entry represents a completed viewing.
  bool get isCompleted => completionState == WatchCompletionState.completed;

  /// Watch progress as a fraction (0.0–1.0), or null when duration is unknown.
  double? get progressFraction {
    if (durationSeconds == null || durationSeconds == 0) return null;
    return positionSeconds / durationSeconds!;
  }

  /// Whether the episode can be resumed from a meaningful position.
  ///
  /// Returns true only when the episode is in progress and the position
  /// is greater than zero.
  bool get canResume =>
      completionState == WatchCompletionState.inProgress && positionSeconds > 0;
}
