/// A provider-agnostic representation of a rating for a media title.
///
/// Preserves the original [value] and [scale] as reported by the provider
/// so Flurre can display ratings faithfully. A normalized 0–10 value is
/// available via [normalized] for cross-provider comparison.
class RatingInfo {
  const RatingInfo({
    required this.value,
    required this.scale,
    this.normalizedValue,
    this.source,
  });

  /// The original rating value as reported by the provider.
  final double value;

  /// The scale the provider uses (e.g. 10.0, 100.0, 5.0).
  final double scale;

  /// Explicitly stored normalized value on a 0–10 scale.
  ///
  /// When provided, [normalized] returns this value directly instead of
  /// computing from [value] and [scale]. Useful when the provider's own
  /// normalization differs from a simple linear conversion.
  final double? normalizedValue;

  /// The provider or source that supplied this rating.
  final String? source;

  // ── Computed ─────────────────────────────────────────────────────────────

  /// Rating on a 0–10 scale.
  ///
  /// Returns [normalizedValue] if explicitly supplied; otherwise computes
  /// `(value / scale) * 10`. Returns null if [scale] is zero.
  double? get normalized {
    if (normalizedValue != null) return normalizedValue;
    if (scale == 0) return null;
    return (value / scale) * 10.0;
  }
}
