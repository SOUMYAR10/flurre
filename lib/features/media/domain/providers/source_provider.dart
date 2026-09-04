import 'provider_identity.dart';

/// A playback source discovered for a media item.
class PlaybackSource {
  const PlaybackSource({
    required this.providerId,
    required this.providerMediaId,
    required this.episodeNumber,
    required this.url,
    this.quality,
    this.language,
  });

  final String providerId;
  final String providerMediaId;
  final int episodeNumber;
  final String url;
  final String? quality;
  final String? language;
}

/// Contract for providers that discover playback sources.
abstract interface class SourceProvider {
  ProviderIdentity get identity;

  /// Returns available playback sources for a given episode.
  Future<List<PlaybackSource>> getSources(
    String providerMediaId,
    int episodeNumber,
  );
}
