import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../presentation/widgets/empty_state_view.dart';
import '../../../presentation/widgets/error_state_view.dart';
import 'search_notifier.dart';
import 'search_result_card.dart';
import 'search_state.dart';

/// Functional search screen connected to the real metadata architecture.
///
/// Uses [SearchNotifier] which delegates to [MetadataSearchOrchestrator].
/// Never calls AniList or any provider directly.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSubmit(String query) {
    _focusNode.unfocus();
    ref.read(searchNotifierProvider.notifier).search(query);
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchNotifierProvider);

    return Scaffold(
      backgroundColor: FlurreColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Search bar ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FlurreDimensions.spaceMD,
                FlurreDimensions.spaceMD,
                FlurreDimensions.spaceMD,
                FlurreDimensions.spaceSM,
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                style: FlurreTextStyles.bodyLarge,
                textInputAction: TextInputAction.search,
                onSubmitted: _onSubmit,
                decoration: InputDecoration(
                  hintText: 'Search anime...',
                  hintStyle: FlurreTextStyles.bodyMedium,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: FlurreColors.textSecondary,
                  ),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: FlurreColors.textSecondary,
                          ),
                          onPressed: () {
                            _controller.clear();
                            ref
                                .read(searchNotifierProvider.notifier)
                                .search('');
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: FlurreColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      FlurreDimensions.radiusMD,
                    ),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      FlurreDimensions.radiusMD,
                    ),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      FlurreDimensions.radiusMD,
                    ),
                    borderSide: const BorderSide(
                      color: FlurreColors.primary,
                      width: 1,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: FlurreDimensions.spaceMD,
                    vertical: FlurreDimensions.spaceMD,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),

            // ── Content area ────────────────────────────────────────────
            Expanded(
              child: switch (searchState) {
                SearchInitial() => _buildInitialState(),
                SearchLoading() => _buildLoadingState(),
                SearchSuccess(
                  :final results,
                  :final provenance,
                  :final hasPartialFailures,
                ) =>
                  _buildSuccessState(results, provenance, hasPartialFailures),
                SearchEmpty(:final query) => _buildEmptyState(query),
                SearchError(:final message) => _buildErrorState(message),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search, size: 64, color: FlurreColors.textDisabled),
          const SizedBox(height: FlurreDimensions.spaceMD),
          Text(
            'Search anime across providers',
            style: FlurreTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: FlurreColors.primary),
    );
  }

  Widget _buildSuccessState(
    List results,
    Map<String, Set<String>> provenance,
    bool hasPartialFailures,
  ) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(
        horizontal: FlurreDimensions.spaceMD,
        vertical: FlurreDimensions.spaceSM,
      ),
      itemCount: results.length,
      separatorBuilder: (_, _) =>
          const SizedBox(height: FlurreDimensions.spaceSM),
      itemBuilder: (context, index) {
        final media = results[index];
        final badges =
            provenance[media.id] ??
            media.providerIds.map((p) => p.provider).toSet();
        return SearchResultCard(
          media: media,
          providerBadges: badges,
          onTap: () {
            final parts = media.id.split(':');
            if (parts.length >= 2) {
              final pid = (provider: parts[0], id: parts[1]);
              context.push('/media/${pid.provider}/${pid.id}');
            }
          },
        );
      },
    );
  }

  Widget _buildEmptyState(String query) {
    return EmptyStateView(
      icon: Icons.search_off,
      message: 'No results found for "$query"',
    );
  }

  Widget _buildErrorState(String message) {
    return ErrorStateView(
      message: message,
      onRetry: () => ref.read(searchNotifierProvider.notifier).retry(),
    );
  }
}
