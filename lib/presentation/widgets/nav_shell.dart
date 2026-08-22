import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Persistent navigation shell that wraps the five top-level destinations.
///
/// Receives [child] from [ShellRoute] and renders the correct
/// [NavigationBar] item as selected based on the current route.
class NavShell extends StatelessWidget {
  const NavShell({super.key, required this.child});

  final Widget child;

  static const _destinations = [
    _NavDestination('/home', 'Home', Icons.home_outlined, Icons.home),
    _NavDestination('/search', 'Search', Icons.search_outlined, Icons.search),
    _NavDestination(
      '/library',
      'Library',
      Icons.video_library_outlined,
      Icons.video_library,
    ),
    _NavDestination(
      '/history',
      'History',
      Icons.history_outlined,
      Icons.history,
    ),
    _NavDestination(
      '/settings',
      'Settings',
      Icons.settings_outlined,
      Icons.settings,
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
    final location = GoRouterState.of(context).uri.toString();
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex(location),
        onDestinationSelected: (index) =>
            context.go(_destinations[index].path),
        destinations: _destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

final class _NavDestination {
  const _NavDestination(this.path, this.label, this.icon, this.selectedIcon);
  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}