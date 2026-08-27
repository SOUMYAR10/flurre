import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';

/// Persistent navigation shell.
///
/// - Narrow (< [FlurreDimensions.breakpointTablet]): Material 3
///   [NavigationBar] at the bottom (phone / small Android).
/// - Wide (≥ breakpoint): [NavigationRail] on the left
///   (tablet / Windows).  The rail is extended (shows labels) when the
///   screen is ≥ [FlurreDimensions.breakpointDesktop].
class NavShell extends StatelessWidget {
  const NavShell({super.key, required this.child});

  final Widget child;

  static const _destinations = [
    _NavDest('/home', 'Home', Icons.home_outlined, Icons.home_rounded),
    _NavDest('/search', 'Search', Icons.search_outlined, Icons.search_rounded),
    _NavDest(
      '/library',
      'Library',
      Icons.video_library_outlined,
      Icons.video_library_rounded,
    ),
    _NavDest('/history', 'History', Icons.history_outlined, Icons.history_rounded),
    _NavDest(
      '/settings',
      'Settings',
      Icons.settings_outlined,
      Icons.settings_rounded,
    ),
  ];

  int _selectedIndex(String location) {
    for (var i = 0; i < _destinations.length; i++) {
      if (location.startsWith(_destinations[i].path)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final location = GoRouterState.of(context).uri.toString();
        final selectedIndex = _selectedIndex(location);
        final isWide =
            constraints.maxWidth >= FlurreDimensions.breakpointTablet;

        return isWide
            ? _WideShell(
                destinations: _destinations,
                selectedIndex: selectedIndex,
                child: child,
              )
            : _NarrowShell(
                destinations: _destinations,
                selectedIndex: selectedIndex,
                child: child,
              );
      },
    );
  }
}

// ── Narrow layout (bottom navigation bar) ────────────────────────────────────

class _NarrowShell extends StatelessWidget {
  const _NarrowShell({
    required this.destinations,
    required this.selectedIndex,
    required this.child,
  });

  final List<_NavDest> destinations;
  final int selectedIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FlurreColors.background,
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => context.go(destinations[i].path),
        destinations: destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon:
                    Icon(d.selectedIcon, color: FlurreColors.primary),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

// ── Wide layout (navigation rail) ────────────────────────────────────────────

class _WideShell extends StatelessWidget {
  const _WideShell({
    required this.destinations,
    required this.selectedIndex,
    required this.child,
  });

  final List<_NavDest> destinations;
  final int selectedIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isExtended =
        screenWidth >= FlurreDimensions.breakpointDesktop;

    return Scaffold(
      backgroundColor: FlurreColors.background,
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (i) =>
                context.go(destinations[i].path),
            extended: isExtended,
            scrollable: true,
            minWidth: FlurreDimensions.navRailMinWidth,
            minExtendedWidth: FlurreDimensions.navRailExtendedWidth,
            destinations: destinations
                .map(
                  (d) => NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
                )
                .toList(),
          ),
          const VerticalDivider(
            thickness: 1,
            width: 1,
            color: FlurreColors.border,
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// ── Destination descriptor ────────────────────────────────────────────────────

final class _NavDest {
  const _NavDest(this.path, this.label, this.icon, this.selectedIcon);

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}