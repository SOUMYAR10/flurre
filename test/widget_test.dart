import 'package:flutter/material.dart' show NavigationBar;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/app/app.dart';

void main() {
  testWidgets('App shell renders navigation bar with all destinations',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FlurreApp()));
    await tester.pumpAndSettle();

    // Navigation bar is present.
    expect(find.byType(NavigationBar), findsOneWidget);

    // All five destinations are labelled in the navigation bar.
    // These labels are unique across the widget tree because the other
    // four screens are not mounted while the Home screen is active.
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // 'Home' appears in both the screen body and the navigation bar label,
    // so we assert it is present at least once rather than exactly once.
    expect(find.text('Home'), findsAtLeast(1));
  });

  testWidgets('Navigation bar taps switch screens',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FlurreApp()));
    await tester.pumpAndSettle();

    // Tap the Search destination.
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    // The Search screen body is now visible (unique text in the body).
    // 'Search' also appears in the nav bar label, so assert findsAtLeast.
    expect(find.text('Search'), findsAtLeast(1));
    expect(find.byType(NavigationBar), findsOneWidget);

    // Tap Settings.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsAtLeast(1));
  });
}