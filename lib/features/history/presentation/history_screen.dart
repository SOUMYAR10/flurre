import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../home/di/home_providers.dart';
import '../../media/domain/models/continue_watching_entry.dart';
import '../../../presentation/widgets/continue_watching_card.dart';

class HistoryNotifier
    extends AutoDisposeAsyncNotifier<List<ContinueWatchingEntry>> {
  bool hasMore = true;
  bool _isLoadingMore = false;
  static const int _limit = 30;

  @override
  Future<List<ContinueWatchingEntry>> build() async {
    hasMore = true;
    _isLoadingMore = false;
    final repo = ref.watch(homeRepositoryProvider);
    final items = await repo.getHistory(limit: _limit, offset: 0);
    if (items.length < _limit) hasMore = false;
    return items;
  }

  Future<void> fetchNextPage() async {
    if (_isLoadingMore || !hasMore) return;
    final currentItems = state.valueOrNull ?? [];
    _isLoadingMore = true;
    try {
      final repo = ref.read(homeRepositoryProvider);
      final newItems = await repo.getHistory(
        limit: _limit,
        offset: currentItems.length,
      );
      if (newItems.length < _limit) {
        hasMore = false;
      }
      state = AsyncData([...currentItems, ...newItems]);
    } catch (e) {
      // Silently fail on pagination errors for now
    } finally {
      _isLoadingMore = false;
    }
  }
}

final historyProvider =
    AsyncNotifierProvider.autoDispose<
      HistoryNotifier,
      List<ContinueWatchingEntry>
    >(HistoryNotifier.new);

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(historyProvider.notifier).fetchNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyProvider);

    return Scaffold(
      backgroundColor: FlurreColors.background,
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: FlurreColors.surface,
      ),
      body: state.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text(
                'No watch history.',
                style: TextStyle(color: FlurreColors.textSecondary),
              ),
            );
          }
          return GridView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
            ),
            itemCount:
                items.length +
                (ref.watch(historyProvider.notifier).hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == items.length) {
                return const Center(
                  child: CircularProgressIndicator(color: FlurreColors.primary),
                );
              }
              final entry = items[index];
              return LayoutBuilder(
                builder: (context, constraints) {
                  return ContinueWatchingCard(
                    item: entry,
                    width: constraints.maxWidth,
                    onTap: () {
                      final parts = entry.media.id.split(':');
                      if (parts.length >= 2) {
                        context.push('/media/${parts[0]}/${parts[1]}');
                      }
                    },
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: FlurreColors.primary),
        ),
        error: (err, stack) => const Center(
          child: Text(
            'Failed to load history.',
            style: TextStyle(color: FlurreColors.error),
          ),
        ),
      ),
    );
  }
}
