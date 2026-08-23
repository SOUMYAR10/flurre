/// Lightweight record of which provider supplied each key metadata field.
///
/// Allows Flurre to understand data origin, replace stale data, and fall
/// back to an alternative provider when one lacks information.
///
/// All fields are optional; a null value means the source is unknown or
/// the field was not populated.
class MediaProvenance {
  const MediaProvenance({
    this.titleSource,
    this.artworkSource,
    this.descriptionSource,
    this.ratingSource,
    this.episodeMetadataSource,
  });

  /// Provider that supplied the canonical title.
  final String? titleSource;

  /// Provider that supplied the primary artwork.
  final String? artworkSource;

  /// Provider that supplied the description/synopsis.
  final String? descriptionSource;

  /// Provider that supplied rating information.
  final String? ratingSource;

  /// Provider that supplied episode/season metadata.
  final String? episodeMetadataSource;
}
