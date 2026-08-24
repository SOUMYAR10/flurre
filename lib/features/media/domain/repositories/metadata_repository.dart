import '../media.dart';
import '../services/metadata_resolver.dart';
import '../value_objects/provider_preference.dart';
import '../value_objects/search_result.dart';

/// Abstraction over the metadata provider layer.
///
/// Responsibilities:
/// - Search across eligible [MetadataProvider]s via the orchestrator.
/// - Retrieve individual media titles from a named provider.
/// - Return normalised domain results.
/// - Preserve provider identity in results.
/// - Isolate individual provider failures.
///
/// The repository does not know provider-specific HTTP details.
/// Caching will be inserted between this layer and its callers in a
/// future phase.
abstract interface class MetadataRepository {
  /// Searches all eligible providers for [query].
  ///
  /// Use [preference] to constrain or order which providers participate.
  Future<AggregatedSearchResult> search(
    String query, {
    ProviderPreference? preference,
  });

  /// Retrieves full metadata for a title from a specific provider.
  ///
  /// Returns null when the provider is unknown, not registered, or the
  /// title is not found.
  Future<Media?> getMedia(String providerId, String providerMediaId);

  /// Resolves multi-provider results into a canonical [ResolvedMedia].
  ///
  /// Returns null when resolution is not possible.
  Future<ResolvedMedia?> resolve(AggregatedSearchResult result);
}
