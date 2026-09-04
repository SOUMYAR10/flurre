import '../../media/domain/media.dart';
import '../../media/domain/models/continue_watching_entry.dart';

/// Immutable state for the home screen.
sealed class HomeState {
  const HomeState();
}

/// Home screen data is loading.
final class HomeLoading extends HomeState {
  const HomeLoading();
}

/// Home screen data loaded successfully.
final class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.featured,
    required this.continueWatching,
    required this.watchlist,
    required this.recentlyWatched,
    required this.discover,
  });

  final List<Media> featured;
  final List<ContinueWatchingEntry> continueWatching;
  final List<Media> watchlist;
  final List<Media> recentlyWatched;
  final List<Media> discover;
}

/// Home screen data failed to load.
final class HomeError extends HomeState {
  const HomeError({required this.message});
  final String message;
}
