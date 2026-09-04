import '../domain/media.dart';
import '../domain/episode.dart';

/// Immutable state hierarchy for the media detail screen.
sealed class MediaDetailState {
  const MediaDetailState();
}

/// Detail data is loading from cache or provider.
final class MediaDetailLoading extends MediaDetailState {
  const MediaDetailLoading();
}

/// Detail data loaded successfully.
final class MediaDetailLoaded extends MediaDetailState {
  const MediaDetailLoaded({
    required this.media,
    required this.episodes,
    this.isFetchingSeason = false,
  });
  final Media media;
  final List<Episode> episodes;
  final bool isFetchingSeason;
}

/// Detail data failed to load.
final class MediaDetailError extends MediaDetailState {
  const MediaDetailError({required this.message});
  final String message;
}
