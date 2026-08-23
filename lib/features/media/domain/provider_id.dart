/// Identifies a media item within a specific external provider's system.
///
/// The [provider] string is a stable, opaque key for the provider type
/// (e.g. 'anilist', 'mal', 'tmdb'). The [id] is the provider-specific
/// identifier for that item.
///
/// Adding new providers never requires changing this class.
class ProviderId {
  const ProviderId({
    required this.provider,
    required this.id,
    this.url,
  });

  /// Stable, opaque identifier for the provider type.
  final String provider;

  /// Provider-specific identifier for the media item.
  final String id;

  /// Optional URL or reference on the provider's platform.
  final String? url;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProviderId &&
          runtimeType == other.runtimeType &&
          provider == other.provider &&
          id == other.id;

  @override
  int get hashCode => Object.hash(provider, id);

  @override
  String toString() => 'ProviderId(provider: $provider, id: $id)';
}
