import '../episode.dart';
import '../media.dart';

/// Represents an item in the Continue Watching carousel.
class ContinueWatchingEntry {
  const ContinueWatchingEntry({
    required this.media,
    required this.progress,
    this.episode,
  });

  /// The series being watched.
  final Media media;

  /// The current episode the user was watching.
  final Episode? episode;

  /// Progress from 0.0 to 1.0.
  final double progress;
}
