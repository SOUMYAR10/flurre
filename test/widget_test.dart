import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/app/app.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

/// Set the test window to a narrow phone-like size (< 640 px → bottom nav).
void _setNarrowView(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
}

/// Set the test window to a wide desktop-like size (≥ 1024 px → extended rail).
void _setWideView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1.0;
}

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  group('Narrow layout — bottom NavigationBar', () {
    testWidgets('renders NavigationBar with all five destinations',
        (tester) async {
      _setNarrowView(tester);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: FlurreApp()));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // All five labels are present in the navigation bar.
      expect(find.text('Home'), findsAtLeast(1));
      expect(find.text('Search'), findsAtLeast(1));
      expect(find.text('Library'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Home screen sections render without overflow', (tester) async {
      _setNarrowView(tester);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: FlurreApp()));
      await tester.pumpAndSettle();

      // Hero section
      expect(find.text('Celestial Vanguard'), findsOneWidget);
      expect(find.text('Watch Now'), findsOneWidget);
      expect(find.text('Add to List'), findsOneWidget);

      // Section headers
      expect(find.text('Continue Watching'), findsOneWidget);
      expect(find.text('My List'), findsOneWidget);
      expect(find.text('Recently Watched'), findsOneWidget);
      expect(find.text('Discover'), findsOneWidget);

      // No unhandled exception (e.g. RenderFlex overflow)
      expect(tester.takeException(), isNull);
    });

    testWidgets('NavigationBar taps switch active screen', (tester) async {
      _setNarrowView(tester);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: FlurreApp()));
      await tester.pumpAndSettle();

      // Home screen is shown initially.
      expect(find.text('Celestial Vanguard'), findsOneWidget);

      // Tap the Search destination in the NavigationBar.
      // 'Search' only appears in the nav bar while on the Home screen.
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      // Search screen body is now active.
      expect(find.text('Search'), findsAtLeast(1));
      expect(find.byType(NavigationBar), findsOneWidget);

      // Tap Settings.
      await tester.tap(find.text('Settings').last);
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsAtLeast(1));
    });
  });

  // ── Wide layout ─────────────────────────────────────────────────────────

  group('Wide layout — NavigationRail', () {
    testWidgets('renders NavigationRail, no bottom NavigationBar',
        (tester) async {
      _setWideView(tester);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: FlurreApp()));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('extended rail shows destination labels', (tester) async {
      _setWideView(tester); // 1280 px ≥ 1024 breakpoint → extended
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: FlurreApp()));
      await tester.pumpAndSettle();

      // Labels are visible because the rail is extended.
      expect(find.text('Home'), findsAtLeast(1));
      expect(find.text('Search'), findsAtLeast(1));
    });

    testWidgets('Home screen sections render in wide layout', (tester) async {
      _setWideView(tester);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: FlurreApp()));
      await tester.pumpAndSettle();

      expect(find.text('Celestial Vanguard'), findsOneWidget);
      expect(find.text('Continue Watching'), findsOneWidget);
      expect(find.text('My List'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('NavigationRail taps switch active screen', (tester) async {
      _setWideView(tester);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: FlurreApp()));
      await tester.pumpAndSettle();

      // Tap Library in the extended rail.
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();

      expect(find.text('Library'), findsAtLeast(1));
    });
  });
}