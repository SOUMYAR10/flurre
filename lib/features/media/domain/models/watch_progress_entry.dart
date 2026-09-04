/// Records how far a user has watched a specific episode on an external
/// account provider.
class WatchProgressEntry {
  const WatchProgressEntry({
    required this.providerId,
    required this.providerMediaId,
    required this.episodesWatched,
    this.score,
    this.updatedAt,
  });

  /// The [ProviderIdentity.providerId] that owns this progress record.
  final String providerId;

  /// The media's identifier on the external service.
  final String providerMediaId;

  /// Total number of episodes the user has completed.
  final int episodesWatched;

  /// User-assigned score on the provider's scale. Null if unscored.
  final double? score;

  /// When this progress was last updated (local system time).
  final DateTime? updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WatchProgressEntry &&
          providerId == other.providerId &&
          providerMediaId == other.providerMediaId;

  @override
  int get hashCode => Object.hash(providerId, providerMediaId);
}
