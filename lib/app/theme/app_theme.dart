import 'package:flutter/material.dart';

/// Flurre design tokens and theme configuration.
///
/// The app defaults to dark mode. Light mode is provided as a fallback
/// and will be refined in the design-system phase.
abstract final class FlurreTheme {
  // Brand colours
  static const Color primary = Color(0xFF7B5CF0);
  static const Color primaryContainer = Color(0xFF4A3291);

  // Dark palette
  static const Color darkBackground = Color(0xFF0F0F17);
  static const Color darkSurface = Color(0xFF1A1A2E);
  static const Color darkSurfaceVariant = Color(0xFF242438);

  static ThemeData dark() {
    final base = ColorScheme.dark(
      primary: primary,
      primaryContainer: primaryContainer,
      surface: darkSurface,
      onSurface: const Color(0xFFE8E8F0),
      onSurfaceVariant: const Color(0xFFAAABC0),
      outline: const Color(0xFF3A3A55),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: base,
      scaffoldBackgroundColor: darkBackground,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primary.withAlpha(51), // ~20% opacity
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(seedColor: primary),
    );
  }
}