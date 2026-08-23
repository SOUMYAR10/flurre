import '../provider_capability.dart';

/// Minimal identity contract that all Flurre provider types satisfy.
///
/// Implementing [ProviderIdentity] allows Flurre to enumerate, display,
/// and route requests to any provider type uniformly without depending on
/// its specific role (metadata, episodes, recommendations, or sources).
///
/// Callers should check [capabilities] before invoking optional operations
/// to handle providers that support only a subset of the full API surface.
abstract class ProviderIdentity {
  /// Stable, opaque identifier for the provider (e.g. 'anilist', 'mal').
  String get providerId;

  /// Human-readable display name shown in settings and attribution UI.
  String get displayName;

  /// The set of capabilities this provider supports.
  Set<ProviderCapability> get capabilities;
}