import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../media/domain/media.dart';
import '../../media/domain/models/continue_watching_entry.dart';
import '../../media/di/media_providers.dart';
import '../../media/domain/services/crunchyroll_import_service.dart';

import '../di/home_providers.dart';
import 'home_state.dart';

final homeNotifierProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);

class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() {
    _load();
    return const HomeLoading();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(homeRepositoryProvider);

      // Fire-and-forget sync for CR continue watching
      Future.microtask(() async {
        try {
          final crAccount = ref.read(
            crunchyrollAccountProviderInstanceProvider,
          );
          if (crAccount.isAuthenticated) {
            final crService = ref.read(crunchyrollImportServiceProvider);
            final data = await crService.fetchData();
            final result = await crService.importData(
              data,
              options: const CrunchyrollImportOptions(
                includeHistory: true,
                includeWatchlist: true,
                includeProgress: true,
                includeDates: false,
                includeCrunchylists: false,
              ),
            );
            if (result.importedSeries > 0 ||
                result.importedEpisodes > 0 ||
                result.importedWatchlistItems > 0) {
              // Update state with fresh lists
              final freshContinueWatching = await repo.getContinueWatching();
              final freshWatchlist = await repo.getWatchlist();
              if (state is HomeLoaded) {
                final current = state as HomeLoaded;
                state = HomeLoaded(
                  featured: current.featured,
                  continueWatching: freshContinueWatching,
                  watchlist: freshWatchlist,
                  recentlyWatched: current.recentlyWatched,
                  discover: current.discover,
                );
              }
            }
          }
        } catch (_) {}
      });

      final results = await Future.wait([
        repo.getFeatured(),
        repo.getContinueWatching(),
        repo.getWatchlist(),
        repo.getRecentlyWatched(),
        repo.getDiscover(),
      ]);

      state = HomeLoaded(
        featured: results[0] as List<Media>,
        continueWatching: results[1] as List<ContinueWatchingEntry>,
        watchlist: results[2] as List<Media>,
        recentlyWatched: results[3] as List<Media>,
        discover: results[4] as List<Media>,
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
