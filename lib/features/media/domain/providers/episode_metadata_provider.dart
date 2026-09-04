import '../episode.dart';
import 'provider_identity.dart';

/// Contract for providers that supply episode-level metadata.
abstract interface class EpisodeMetadataProvider {
  ProviderIdentity get identity;

  /// Returns episode metadata for [providerMediaId], ordered by episode number.
  Future<List<Episode>> getEpisodes(String providerMediaId);

  /// Returns episode metadata for a specific season.
  Future<List<Episode>> getEpisodesForSeason(String seasonId);

  /// Returns metadata for a single episode.
  Future<Episode?> getEpisode(String providerMediaId, int episodeNumber);

  /// Returns metadata for a single episode by its unique provider episode ID.
  Future<Episode?> getEpisodeById(String episodeId);
}
