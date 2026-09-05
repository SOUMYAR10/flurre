import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../presentation/widgets/error_state_view.dart';
import '../../../presentation/widgets/media_card.dart';
import 'library_notifier.dart';
import 'library_state.dart';
import 'playlists_notifier.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(libraryNotifierProvider.notifier).fetchNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: FlurreColors.background,
        appBar: AppBar(
          title: const Text('Library'),
          backgroundColor: FlurreColors.surface,
          bottom: const TabBar(
            labelColor: FlurreColors.primary,
            unselectedLabelColor: FlurreColors.textSecondary,
            indicatorColor: FlurreColors.primary,
            tabs: [
              Tab(text: 'My List'),
              Tab(text: 'Playlists'),
            ],
          ),
        ),
        body: TabBarView(
          children: [_buildWatchlistTab(), _buildPlaylistsTab()],
        ),
      ),
    );
  }

  Widget _buildWatchlistTab() {
    final state = ref.watch(libraryNotifierProvider);

    return switch (state) {
      LibraryLoading() => const Center(
        child: CircularProgressIndicator(color: FlurreColors.primary),
      ),
      LibraryError(:final message) => ErrorStateView(
        message: message,
        showBackButton: false,
        onRetry: () => ref.read(libraryNotifierProvider.notifier).retry(),
      ),
      LibraryLoaded(:final items) =>
        items.isEmpty
            ? const Center(
                child: Text(
                  'Your library is empty.',
                  style: TextStyle(color: FlurreColors.textSecondary),
                ),
              )
            : GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(FlurreDimensions.spaceSM),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 160,
                  childAspectRatio: 0.49,
                  crossAxisSpacing: FlurreDimensions.spaceSM,
                  mainAxisSpacing: FlurreDimensions.spaceSM,
                ),
                itemCount:
                    items.length +
                    (ref.watch(libraryNotifierProvider.notifier).hasMore
                        ? 1
                        : 0),
                itemBuilder: (context, index) {
                  if (index == items.length) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: FlurreColors.primary,
                      ),
                    );
                  }
                  final item = items[index];
                  return MediaCard(
                    item: item,
                    onTap: () {
                      final parts = item.id.split(':');
                      if (parts.length >= 2) {
                        context.push('/media/${parts[0]}/${parts[1]}');
                      }
                    },
                  );
                },
              ),
    };
  }

  Widget _buildPlaylistsTab() {
    final state = ref.watch(playlistsNotifierProvider);

    return switch (state) {
      PlaylistsLoading() => const Center(
        child: CircularProgressIndicator(color: FlurreColors.primary),
      ),
      PlaylistsError(:final message) => ErrorStateView(
        message: message,
        showBackButton: false,
        onRetry: () => ref.read(playlistsNotifierProvider.notifier).retry(),
      ),
      PlaylistsLoaded(:final playlists) =>
        playlists.isEmpty
            ? const Center(
                child: Text(
                  'No playlists found.',
                  style: TextStyle(color: FlurreColors.textSecondary),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(FlurreDimensions.spaceMD),
                itemCount: playlists.length,
                itemBuilder: (context, index) {
                  final playlist = playlists[index];
                  return Card(
                    color: FlurreColors.surface,
                    margin: const EdgeInsets.only(
                      bottom: FlurreDimensions.spaceMD,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(FlurreDimensions.spaceMD),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            playlist.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: FlurreColors.textPrimary,
                            ),
                          ),
                          if (playlist.provider == 'crunchyroll')
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: Text(
                                'Imported from Crunchyroll',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: FlurreColors.primarySubtle,
                                ),
                              ),
                            ),
                          const SizedBox(height: FlurreDimensions.spaceMD),
                          if (playlist.items.isEmpty)
                            const Text(
                              'Empty playlist',
                              style: TextStyle(
                                color: FlurreColors.textSecondary,
                              ),
                            )
                          else
                            SizedBox(
                              height: 250,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: playlist.items.length,
                                separatorBuilder: (_, _) => const SizedBox(
                                  width: FlurreDimensions.spaceSM,
                                ),
                                itemBuilder: (context, itemIndex) {
                                  final item = playlist.items[itemIndex].media;
                                  return SizedBox(
                                    width: 120,
                                    child: MediaCard(
                                      item: item,
                                      onTap: () {
                                        final parts = item.id.split(':');
                                        if (parts.length >= 2) {
                                          context.push(
                                            '/media/${parts[0]}/${parts[1]}',
                                          );
                                        }
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    };
  }
}
