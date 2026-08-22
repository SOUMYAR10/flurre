import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/app_text_styles.dart';
import '../data/home_mock_data.dart';
import 'sections/continue_watching_section.dart';
import 'sections/discover_section.dart';
import 'sections/hero_section.dart';
import 'sections/media_row_section.dart';

/// The root home screen, composed of standalone section widgets.
///
/// [HomeMockData] is the sole data source. Replace each reference with a
/// repository/provider call when the data layer is introduced.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FlurreColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HomeHeader(),
              HeroSection(items: HomeMockData.featured),
              ContinueWatchingSection(items: HomeMockData.continueWatching),
              MediaRowSection(
                title: 'My List',
                items: HomeMockData.watchlist,
                actionLabel: 'See All',
                onAction: () {},
              ),
              MediaRowSection(
                title: 'Recently Watched',
                items: HomeMockData.recentlyWatched,
                actionLabel: 'See All',
                onAction: () {},
              ),
              DiscoverSection(items: HomeMockData.discover),
              const SizedBox(height: FlurreDimensions.spaceLG),
            ],
          ),
        ),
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