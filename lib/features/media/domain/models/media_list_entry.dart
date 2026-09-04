/// Status of a title in a user's list on an external service.
enum MediaListStatus {
  planning,
  watching,
  completed,
  dropped,
  paused,
  rewatching,
}

/// Represents a single entry in a user's anime/media list on an external
/// account provider.
///
/// All IDs are provider-scoped; Flurre's internal resolution happens
/// separately in the metadata resolver.
class MediaListEntry {
  const MediaListEntry({
    required this.providerId,
    required this.providerMediaId,
    required this.status,
    this.score,
    this.episodesWatched,
    this.title,
    this.posterUrl,
    this.startedAt,
    this.completedAt,
  });

  /// The [ProviderIdentity.providerId] that owns this list entry.
  final String providerId;

  /// The media's identifier on the external service.
  final String providerMediaId;

  final MediaListStatus status;

  /// User-assigned score on the provider's own scale. Null if unscored.
  final double? score;

  /// Number of episodes watched, as recorded by the provider.
  final int? episodesWatched;

  /// Cached title from the provider for display before resolution.
  final String? title;
  
  final String? posterUrl;
  final DateTime? startedAt;
  final DateTime? completedAt;



  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaListEntry &&
          providerId == other.providerId &&
          providerMediaId == other.providerMediaId;

  @override
  int get hashCode => Object.hash(providerId, providerMediaId);
}