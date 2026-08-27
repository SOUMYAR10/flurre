import '../media.dart';
import '../value_objects/search_result.dart';

/// A resolved [Media] entity with full provenance information.
class ResolvedMedia {
  const ResolvedMedia({
    required this.media,
    required this.provenance,
  });

  /// The resolved canonical [Media] object.
  final Media media;

  /// Map from [ProviderIdentity.providerId] → provider-specific media ID.
  ///
  /// Preserves the chain of evidence so Flurre can later call any of the
  /// contributing providers for deeper metadata or episode data.
  final Map<String, String> provenance;
}

/// Contract for resolving multiple provider results into a single canonical
/// [Media] entity.
///
/// Future implementations will handle:
/// - Title normalisation across languages
/// - Fuzzy title matching
/// - External database cross-referencing
/// - Confidence scoring
/// - Conflict resolution between providers
///
/// For this phase the contract is defined but no merge algorithm is applied.
abstract interface class MetadataResolver {
  /// Attempts to resolve [providerResults] into a canonical list of [ResolvedMedia].
  ///
  /// Merges results across providers that are confidently matched.
  Future<List<ResolvedMedia>> resolve(List<ProviderSearchResult> providerResults);

  /// Resolves a single provider result with minimal provenance.
  ///
  /// Useful for detail screens where only one provider was queried.
  Future<ResolvedMedia?> resolveSingle(
    String providerId,
    Media media,
  );
}
