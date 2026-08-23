import 'provider_id.dart';

/// An immutable representation of a season within a [Media] title.
class Season {
  const Season({
    required this.id,
    required this.mediaId,
    required this.seasonNumber,
    this.title,
    this.episodeCount,
    this.providerIds = const [],
  });

  /// Stable Flurre-internal identifier.
  final String id;

  /// Parent media identifier.
  final String mediaId;

  /// 1-based season number.
  final int seasonNumber;

  /// Display title for the season, if provided.
  final String? title;

  /// Total number of episodes in this season, when known.
  final int? episodeCount;

  /// Provider-specific identifiers for this season.
  final List<ProviderId> providerIds;
}
