import '../provider_capability.dart';

/// Immutable identity and capability contract for all Flurre providers.
///
/// Every provider type ([MetadataProvider], [RecommendationProvider], etc.)
/// exposes exactly one [ProviderIdentity]. Call sites must query
/// [capabilities] before invoking optional operations.
class ProviderIdentity {
  const ProviderIdentity({
    required this.providerId,
    required this.displayName,
    required this.capabilities,
  });

  /// Stable, machine-readable identifier — must never change once shipped.
  final String providerId;

  /// Human-readable name shown in settings and diagnostics.
  final String displayName;

  /// Declared capabilities. No operation outside this set may be called.
  final Set<ProviderCapability> capabilities;
}
