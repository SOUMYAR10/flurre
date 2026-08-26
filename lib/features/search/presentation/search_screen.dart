import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/app_text_styles.dart';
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
                    borderRadius:
                        BorderRadius.circular(FlurreDimensions.radiusMD),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(FlurreDimensions.radiusMD),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(FlurreDimensions.radiusMD),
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
                SearchSuccess(:final results, :final hasPartialFailures) =>
                  _buildSuccessState(results, hasPartialFailures),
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
          const Icon(
            Icons.search,
            size: 64,
            color: FlurreColors.textDisabled,
          ),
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
      child: CircularProgressIndicator(
        color: FlurreColors.primary,
      ),
    );
  }

  Widget _buildSuccessState(List results, bool hasPartialFailures) {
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
        return SearchResultCard(
          media: media,
          onTap: () {
            // No detail route exists yet — scoped for Phase 8B.
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(media.title),
                duration: const Duration(seconds: 1),
                backgroundColor: FlurreColors.surfaceElevated,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off,
            size: 64,
            color: FlurreColors.textDisabled,
          ),
          const SizedBox(height: FlurreDimensions.spaceMD),
          Text(
            'No results found for "$query"',
            style: FlurreTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: FlurreDimensions.spaceXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: FlurreColors.error,
            ),
            const SizedBox(height: FlurreDimensions.spaceMD),
            Text(
              message,
              style: FlurreTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: FlurreDimensions.spaceLG),
            FilledButton.icon(
              onPressed: () {
                ref.read(searchNotifierProvider.notifier).retry();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}