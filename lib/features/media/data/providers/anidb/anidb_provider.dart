import '../../../domain/episode.dart';
import '../../../domain/media.dart';
import '../../../domain/provider_capability.dart';
import '../../../domain/providers/episode_metadata_provider.dart';
import '../../../domain/providers/metadata_provider.dart';
import '../../../domain/providers/provider_identity.dart';
import 'anidb_client.dart';
import 'anidb_mapper.dart';

class AniDbProvider implements MetadataProvider, EpisodeMetadataProvider {
  AniDbProvider(this._client);

  final AniDbClient _client;

  @override
  ProviderIdentity get identity => const ProviderIdentity(
    providerId: AniDbMapper.providerId,
    displayName: 'AniDB',
    capabilities: {
      ProviderCapability.metadata,
      ProviderCapability.episodes,
      ProviderCapability.artwork,
    },
  );

  @override
  Future<List<Media>> search(String query) async {
    // Note: The official AniDB HTTP API does not provide a live search endpoint.
    // According to the official Anime Titles API documentation (https://wiki.anidb.net/API#Anime_Titles),
    // title search requires downloading the daily static dataset (anime-titles.xml.gz),
    // decompressing it, and building a local search index.
    // Since building and syncing a large local SQLite index requires significant
    // background processing and storage, AniDB search is intentionally left disabled
    // in this phase.
    return const [];
  }

  @override
  Future<Media?> getMedia(String providerMediaId) async {
    final id = int.tryParse(providerMediaId);
    if (id == null) return null;

    final anime = await _client.getAnime(id);
    if (anime == null) return null;

    return AniDbMapper.toMedia(anime);
  }

  @override
  Future<List<Episode>> getEpisodes(String providerMediaId) async {
    final id = int.tryParse(providerMediaId);
    if (id == null) return const [];

    final anime = await _client.getAnime(id);
    if (anime == null) return const [];

    final mediaId = 'anidb:${anime.id}';
    return AniDbMapper.toEpisodes(mediaId, anime.episodes);
  }

  @override
  Future<List<Episode>> getEpisodesForSeason(String seasonId) async {
    return const [];
  }

  @override
  Future<Episode?> getEpisode(String providerMediaId, int episodeNumber) async {
    final episodes = await getEpisodes(providerMediaId);
    for (final episode in episodes) {
      if (episode.episodeNumber == episodeNumber) return episode;
    }
    return null;
  }

  @override
  Future<Episode?> getEpisodeById(String episodeId) async {
    return null;
  }
}
