import '../media.dart';
import '../episode.dart';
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
  Future<Media?> getMedia(
    String providerId,
    String providerMediaId, {
    bool allowRefresh = true,
  });

  /// Retrieves all episodes for a canonical media item from a specific provider.
  Future<List<Episode>> getEpisodes(String providerId, String providerMediaId);

  /// Retrieves episodes for a specific season.
  Future<List<Episode>> getEpisodesForSeason(
    String providerId,
    String seasonId,
  );

  /// Retrieves an episode by its unique ID for a specific provider.
  Future<Episode?> getEpisodeById(String providerId, String episodeId);

  /// Resolves multi-provider results into a list of canonical [ResolvedMedia].
  Future<List<ResolvedMedia>> resolve(AggregatedSearchResult result);

  /// Clears the cache for a specific media item to force a refresh on next load.
  Future<void> invalidateCache(String providerId, String providerMediaId);
}
