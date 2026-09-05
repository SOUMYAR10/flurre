import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/di/database_providers.dart';
import '../../media/di/media_providers.dart';
import '../../media/domain/media.dart';

import 'library_state.dart';

final libraryNotifierProvider = NotifierProvider<LibraryNotifier, LibraryState>(
  LibraryNotifier.new,
);

class LibraryNotifier extends Notifier<LibraryState> {
  bool hasMore = true;
  bool _isLoadingMore = false;
  static const int _limit = 30;
  int _offset = 0;

  @override
  LibraryState build() {
    _offset = 0;
    hasMore = true;
    _isLoadingMore = false;
    _load();
    return const LibraryLoading();
  }

  Future<void> _load() async {
    try {
      final results = await _fetchItems(_limit, 0);
      _offset = results.length;
      if (results.length < _limit) hasMore = false;
      state = LibraryLoaded(items: results);
    } catch (e) {
      state = const LibraryError(message: 'Failed to load library items.');
    }
  }

  Future<List<Media>> _fetchItems(int limit, int offset) async {
    final libraryDao = ref.read(appDatabaseProvider).libraryDao;
    final metadataRepo = ref.read(metadataRepositoryProvider);

    final libraryItems = await libraryDao.getAllLibraryItems(
      limit: limit,
      offset: offset,
    );
    final results = <Media>[];

    for (final item in libraryItems) {
      try {
        final internalId = item.mediaId;
        final idx = internalId.indexOf(':');
        if (idx == -1 || idx == internalId.length - 1) continue;
        final providerId = internalId.substring(0, idx);
        final providerMediaId = internalId.substring(idx + 1);

        final resolved = await metadataRepo.getMedia(
          providerId,
          providerMediaId,
          allowRefresh: false,
        );

        if (resolved != null) {
          results.add(resolved);
        }
      } catch (_) {}
    }

    return results;
  }

  Future<void> fetchNextPage() async {
    if (_isLoadingMore || !hasMore) return;
    if (state is! LibraryLoaded) return;

    final currentItems = (state as LibraryLoaded).items;
    _isLoadingMore = true;
    try {
      final newItems = await _fetchItems(_limit, _offset);
      _offset += newItems.length;
      if (newItems.length < _limit) hasMore = false;
      state = LibraryLoaded(items: [...currentItems, ...newItems]);
    } catch (_) {
      // Silently fail on next page error
    } finally {
      _isLoadingMore = false;
    }
  }

  void retry() {
    state = const LibraryLoading();
    _load();
  }
}
