import 'provider_capability.dart';

/// An available source/provider entry associated with a logical media item
/// or episode.
///
/// A [MediaSource] does NOT contain playback URLs or stream references.
/// It describes the existence of a source and its capabilities.
/// The playback layer resolves actual stream URLs separately.
class MediaSource {
  const MediaSource({
    required this.providerId,
    required this.displayName,
    required this.sourceMediaId,
    this.sourceEpisodeId,
    this.capabilities = const <ProviderCapability>{},
    this.referenceMetadata,
  });

  /// Stable identifier for the source provider.
  final String providerId;

  /// Human-readable display name for the source.
  final String displayName;

  /// Provider-specific identifier for the media item at this source.
  final String sourceMediaId;

  /// Provider-specific identifier for a specific episode, if applicable.
  final String? sourceEpisodeId;

  /// Capabilities available through this source.
  final Set<ProviderCapability> capabilities;

  /// Optional opaque reference metadata (e.g. region, quality tags).
  final Map<String, String>? referenceMetadata;
}
