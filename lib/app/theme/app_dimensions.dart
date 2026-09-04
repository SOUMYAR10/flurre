/// Centralized dimension, spacing, and layout tokens for Flurre.
///
/// No raw numeric literals for sizes, radii, or breakpoints should
/// appear in screen or widget files; use these constants instead.
abstract final class FlurreDimensions {
  // ── Spacing scale ────────────────────────────────────────────────────────
  static const double spaceXXS = 2.0;
  static const double spaceXS = 4.0;
  static const double spaceSM = 8.0;
  static const double spaceMD = 16.0;
  static const double spaceLG = 24.0;
  static const double spaceXL = 32.0;
  static const double spaceXXL = 48.0;

  // ── Corner radii ─────────────────────────────────────────────────────────
  static const double radiusSM = 6.0;
  static const double radiusMD = 10.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;

  // ── Accessibility ────────────────────────────────────────────────────────
  static const double minTouchTarget = 48.0;

  // ── Media cards ──────────────────────────────────────────────────────────
  /// Portrait card (2∶3 aspect ratio).
  static const double mediaCardWidth = 130.0;
  static const double mediaCardAspectRatio = 2.0 / 3.0; // width ÷ height

  /// Landscape card (16∶9 aspect ratio).
  static const double continueCardWidth = 200.0;
  static const double continueCardAspectRatio = 16.0 / 9.0;

  // ── Section row heights (card + text labels) ─────────────────────────────
  /// Height for horizontal rows of portrait [MediaCard]s.
  /// thumb 195 + gap 4 + title 40 + genre 16 + buffer 10 = 265 -> 290 for safety
  static const double mediaRowHeight = 290.0;

  /// Height for horizontal rows of [ContinueWatchingCard]s.
  /// thumb 112.5 + gap 4 + title 40 + buffer 15 = ~172
  static const double continueRowHeight = 175.0;

  // ── Hero banner ───────────────────────────────────────────────────────────
  static const double heroBannerMinHeight = 280.0;
  static const double heroBannerMaxHeight = 420.0;

  // ── Navigation ───────────────────────────────────────────────────────────
  static const double navRailMinWidth = 72.0;
  static const double navRailExtendedWidth = 200.0;

  // ── Responsive breakpoints ───────────────────────────────────────────────
  /// ≥ this width: switch from bottom bar to rail navigation.
  static const double breakpointTablet = 640.0;

  /// ≥ this width: expand navigation rail labels.
  static const double breakpointDesktop = 1024.0;
}
