import 'media.dart';

/// A domain-level recommendation referencing a logical [Media] item.
///
/// The provider and reason are optional to allow recommendations from
/// multiple sources to be represented uniformly.
class Recommendation {
  const Recommendation({
    required this.media,
    this.providerId,
    this.reason,
  });

  /// The recommended media item.
  final Media media;

  /// Provider that generated this recommendation, if known.
  final String? providerId;

  /// Human-readable category or reason (e.g. 'Trending', 'Similar to X').
  final String? reason;
}
