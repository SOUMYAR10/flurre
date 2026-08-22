import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';

/// Flurre Material 3 theme factory.
///
/// All raw colour, radius, and sizing values come from [FlurreColors] and
/// [FlurreDimensions]; nothing is hardcoded here.
abstract final class FlurreTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: FlurreColors.primary,
      primaryContainer: FlurreColors.primaryDark,
      surface: FlurreColors.surface,
      onSurface: FlurreColors.textPrimary,
      onSurfaceVariant: FlurreColors.textSecondary,
      outline: FlurreColors.border,
      error: FlurreColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: FlurreColors.background,

      // Navigation bar (narrow / mobile)
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: FlurreColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: FlurreColors.primarySubtle,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ),

      // Navigation rail (wide / desktop)
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: FlurreColors.surface,
        selectedIconTheme:
            IconThemeData(color: FlurreColors.primary),
        selectedLabelTextStyle: TextStyle(
          color: FlurreColors.primary,
          fontWeight: FontWeight.w600,
        ),
        unselectedIconTheme:
            IconThemeData(color: FlurreColors.textSecondary),
        unselectedLabelTextStyle:
            TextStyle(color: FlurreColors.textSecondary),
        indicatorColor: FlurreColors.primarySubtle,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: FlurreColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      dividerTheme: const DividerThemeData(
        color: FlurreColors.border,
        thickness: 1,
      ),

      cardTheme: CardThemeData(
        color: FlurreColors.surfaceVariant,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(FlurreDimensions.radiusMD),
        ),
      ),

      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor:
              WidgetStatePropertyAll(FlurreColors.primary),
          foregroundColor:
              WidgetStatePropertyAll(Colors.white),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: FlurreColors.primary,
        ),
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme:
          ColorScheme.fromSeed(seedColor: FlurreColors.primary),
    );
  }
}