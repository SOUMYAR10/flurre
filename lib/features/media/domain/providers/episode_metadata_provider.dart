import '../episode.dart';
import '../season.dart';
import 'provider_identity.dart';

/// Contract for a provider that supplies episode and season metadata.
abstract class EpisodeMetadataProvider implements ProviderIdentity {
  /// Retrieve all seasons for a media item identified by its
  /// provider-specific ID.
  Future<List<Season>> getSeasons(String providerSpecificMediaId);

  /// Retrieve episodes for a given media item.
  ///
  /// If [seasonNumber] is provided, only episodes for that season are
  /// returned. When omitted, all episodes are returned.
  Future<List<Episode>> getEpisodes(
    String providerSpecificMediaId, {
    int? seasonNumber,
  });

  /// Retrieve a single episode by its provider-specific identifier.
  ///
  /// Returns null if the episode is not found.
  Future<Episode?> getEpisode(String providerSpecificEpisodeId);
}