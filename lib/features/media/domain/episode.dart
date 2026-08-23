import 'artwork.dart';
import 'provider_id.dart';

/// An immutable representation of a single episode.
///
/// An [Episode] does NOT contain playback URLs or source stream references.
/// Those belong to the source-provider layer. This model carries only
/// metadata describing the episode.
class Episode {
  const Episode({
    required this.id,
    required this.mediaId,
    this.seasonId,
    required this.episodeNumber,
    this.title,
    this.description,
    this.thumbnail,
    this.durationSeconds,
    this.airDate,
    this.providerIds = const [],
  });

  /// Stable Flurre-internal identifier.
  final String id;

  /// Parent media identifier.
  final String mediaId;

  /// Parent season identifier, if applicable.
  final String? seasonId;

  /// 1-based episode number within its season or the series.
  final int episodeNumber;

  final String? title;
  final String? description;

  /// Thumbnail artwork for this episode.
  final Artwork? thumbnail;

  /// Runtime in seconds, when known.
  final int? durationSeconds;

  /// Original air/release date, when known.
  final DateTime? airDate;

  /// Provider-specific identifiers for this episode.
  final List<ProviderId> providerIds;
}
