import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/app_text_styles.dart';
import 'home_notifier.dart';
import 'home_state.dart';
import 'sections/continue_watching_section.dart';
import 'sections/discover_section.dart';
import 'sections/hero_section.dart';
import 'sections/media_row_section.dart';

/// The root home screen, composed of standalone section widgets.
///
/// Uses [HomeNotifier] to fetch data from [HomeRepository].
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeNotifierProvider);

    return Scaffold(
      backgroundColor: FlurreColors.background,
      body: SafeArea(
        child: switch (homeState) {
          HomeLoading() => const Center(
              child: CircularProgressIndicator(color: FlurreColors.primary),
            ),
          HomeError(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(FlurreDimensions.spaceXL),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                      onPressed: () => ref.read(homeNotifierProvider.notifier).retry(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          HomeLoaded(
            :final featured,
            :final continueWatching,
            :final watchlist,
            :final recentlyWatched,
            :final discover
          ) =>
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _HomeHeader(),
                  HeroSection(items: featured),
                  ContinueWatchingSection(items: continueWatching),
                  MediaRowSection(
                    title: 'My List',
                    items: watchlist,
                    actionLabel: 'See All',
                    onAction: () {},
                  ),
                  MediaRowSection(
                    title: 'Recently Watched',
                    items: recentlyWatched,
                    actionLabel: 'See All',
                    onAction: () {},
                  ),
                  DiscoverSection(items: discover),
                  const SizedBox(height: FlurreDimensions.spaceLG),
                ],
              ),
            ),
        },
      ),
    );
  }
}

// ── Private widgets ──────────────────────────────────────────────────────────

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceSM,
        FlurreDimensions.spaceSM,
        FlurreDimensions.spaceXS,
      ),
      child: Row(
        children: [
          // App branding
          Text(
            'Flurre',
            style: FlurreTextStyles.displayMedium.copyWith(
              color: FlurreColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 24,
              letterSpacing: -1.0,
            ),
          ),
          const Spacer(),
          // Search shortcut
          Semantics(
            label: 'Open search',
            child: IconButton(
              icon: const Icon(Icons.search_rounded),
              color: FlurreColors.textSecondary,
              tooltip: 'Search',
              onPressed: () => context.go('/search'),
            ),
          ),
          // Profile / settings shortcut
          Semantics(
            label: 'Open settings',
            child: IconButton(
              icon: const Icon(Icons.person_outline_rounded),
              color: FlurreColors.textSecondary,
              tooltip: 'Settings',
              onPressed: () => context.go('/settings'),
            ),
          ),
        ],
      ),
    );
  }
}