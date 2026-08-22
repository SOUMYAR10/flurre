import 'package:flutter/material.dart';

/// Centralized color tokens for Flurre.
///
/// Raw [Color] values must not be scattered across screens or widgets.
/// Always reference a token from this class.
abstract final class FlurreColors {
  // ── Brand ────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF7B5CF0);
  static const Color primaryLight = Color(0xFF9D82F5);
  static const Color primaryDark = Color(0xFF4A3291);

  // ── Dark backgrounds ─────────────────────────────────────────────────────
  static const Color background = Color(0xFF0F0F17);
  static const Color surface = Color(0xFF1A1A2E);
  static const Color surfaceVariant = Color(0xFF242438);
  static const Color surfaceElevated = Color(0xFF2D2D48);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFE8E8F0);
  static const Color textSecondary = Color(0xFFAAABC0);
  static const Color textDisabled = Color(0xFF5A5A78);

  // ── Borders & dividers ───────────────────────────────────────────────────
  static const Color border = Color(0xFF3A3A55);
  static const Color divider = Color(0xFF2A2A42);

  // ── Status ───────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFCF6679);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFB74D);

  // ── Progress ─────────────────────────────────────────────────────────────
  static const Color progressTrack = Color(0xFF3A3A55);
  static const Color progressFill = Color(0xFF7B5CF0);

  // ── Transparent helpers (no withAlpha call-sites needed) ─────────────────
  /// primary @ ~20 % opacity
  static const Color primarySubtle = Color(0x337B5CF0);

  // ── Overlay helpers used on thumbnail / hero surfaces ────────────────────
  /// Very faint white sheen (~5 %) for card depth.
  static const Color thumbnailSheen = Color(0x0EFFFFFF);

  /// White play-icon tint at 20 % – for portrait cards.
  static const Color playIconSubtle = Color(0x33FFFFFF);

  /// White play-icon tint at 60 % – for landscape / continue-watching cards.
  static const Color playIconMedium = Color(0x99FFFFFF);

  /// Dark overlay at ~38 % – hero banner mid-stop.
  static const Color overlayDarkMid = Color(0x60000000);

  /// Dark overlay at ~63 % – card bottom gradient.
  static const Color overlayDarkHeavy = Color(0xA0000000);

  /// Dark overlay at ~86 % – hero banner bottom stop.
  static const Color overlayDarkMax = Color(0xDC000000);

  /// White text at ~70 % – secondary copy on dark images.
  static const Color onDarkTextMedium = Color(0xB3FFFFFF);

  /// White text at ~80 % – primary copy on dark images.
  static const Color onDarkTextStrong = Color(0xCCFFFFFF);

  /// White border / divider at ~40 % on dark images.
  static const Color onDarkBorder = Color(0x66FFFFFF);
}
