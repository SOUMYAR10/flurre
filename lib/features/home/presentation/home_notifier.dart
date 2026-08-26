import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/home_providers.dart';
import 'home_state.dart';

final homeNotifierProvider =
    NotifierProvider<HomeNotifier, HomeState>(HomeNotifier.new);

class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() {
    _load();
    return const HomeLoading();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(homeRepositoryProvider);
      final results = await Future.wait([
        repo.getFeatured(),
        repo.getContinueWatching(),
        repo.getWatchlist(),
        repo.getRecentlyWatched(),
        repo.getDiscover(),
      ]);

      state = HomeLoaded(
        featured: results[0],
        continueWatching: results[1],
        watchlist: results[2],
        recentlyWatched: results[3],
        discover: results[4],
      );
    } catch (e) {
      state = const HomeError(
        message: 'Failed to load home content. Please try again.',
      );
    }
  }

  Future<void> retry() async {
    state = const HomeLoading();
    await _load();
  }
}
