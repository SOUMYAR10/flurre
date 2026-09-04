import '../../../../../core/error/app_error.dart';
import '../../../domain/episode.dart';
import '../../../domain/media.dart';
import '../../../domain/provider_capability.dart';
import '../../../domain/providers/episode_metadata_provider.dart';
import '../../../domain/providers/metadata_provider.dart';
import '../../../domain/providers/provider_identity.dart';
import '../../../domain/providers/recommendation_provider.dart';
import 'tenrai_client.dart';
import 'tenrai_mapper.dart';

class TenraiProvider
    implements
        MetadataProvider,
        RecommendationProvider,
        EpisodeMetadataProvider {
  TenraiProvider(this._client);

  final TenraiClient _client;

  static const _identity = ProviderIdentity(
    providerId: 'tenrai',
    displayName: 'Tenrai',
    capabilities: {
      ProviderCapability.search,
      ProviderCapability.metadata,
      ProviderCapability.artwork,
      ProviderCapability.episodes,
      ProviderCapability.recommendations,
    },
  );

  @override
  ProviderIdentity get identity => _identity;

  // ── MetadataProvider ───────────────────────────────────────────────────────

  @override
  Future<List<Media>> search(String query) async {
    if (query.trim().isEmpty) return const [];
    final dtos = await _client.searchAnime(query);
    return dtos.map(TenraiMapper.toMedia).toList();
  }

  @override
  Future<Media?> getMedia(String providerMediaId) async {
    final id = int.tryParse(providerMediaId);
    if (id == null) {
      throw NetworkError('Tenrai: invalid media ID "$providerMediaId".');
    }
    final dto = await _client.getAnime(id);
    return dto != null ? TenraiMapper.toMedia(dto) : null;
  }

  // ── EpisodeMetadataProvider ────────────────────────────────────────────────

  @override
  Future<List<Episode>> getEpisodes(String providerMediaId) async {
    final id = int.tryParse(providerMediaId);
    if (id == null) {
      throw NetworkError('Tenrai: invalid media ID "$providerMediaId".');
    }

    final episodes = <Episode>[];
    int page = 1;
    bool hasNextPage = true;

    while (hasNextPage) {
      final response = await _client.getEpisodesPaged(id, page: page);
      if (response == null || response.data.isEmpty) {
        break;
      }

      episodes.addAll(response.data.map((e) => TenraiMapper.toEpisode(e, id)));

      hasNextPage = response.pagination.hasNextPage;
      page++;
    }

    return episodes;
  }

  @override
  Future<List<Episode>> getEpisodesForSeason(String seasonId) async {
    return const [];
  }

  @override
  Future<Episode?> getEpisode(String providerMediaId, int episodeNumber) async {
    // Tenrai doesn't seem to have a single episode endpoint in our DTOs,
    // so we can fallback to finding it in the paginated list,
    // or just return null if not strictly required to be efficient.
    // Let's implement a naive fetch.
    final id = int.tryParse(providerMediaId);
    if (id == null) {
      throw NetworkError('Tenrai: invalid media ID "$providerMediaId".');
    }

    // Calculate page based on 100 episodes per page (Jikan default)
    // For safety, let's just use the full fetch or a targeted page if known,
    // but since page size is typically 100, page = ceil(episodeNumber/100).
    int page = ((episodeNumber - 1) ~/ 100) + 1;
    final response = await _client.getEpisodesPaged(id, page: page);
    if (response != null && response.data.isNotEmpty) {
      for (final ep in response.data) {
        if (ep.malId == episodeNumber) {
          return TenraiMapper.toEpisode(ep, id);
        }
      }
    }
    return null;
  }

  @override
  Future<Episode?> getEpisodeById(String episodeId) async {
    // Tenrai does not have a single episode lookup by global ID
    return null;
  }

  // ── RecommendationProvider ─────────────────────────────────────────────────

  @override
  Future<List<Media>> getTrending({int limit = 20}) async {
    final dtos = await _client.getTopAnime(limit: limit);
    return dtos.map(TenraiMapper.toMedia).toList();
  }

  @override
  Future<List<Media>> getPopular({int limit = 20}) async {
    // Top anime can also serve as popular for now
    final dtos = await _client.getTopAnime(limit: limit);
    return dtos.map(TenraiMapper.toMedia).toList();
  }

  @override
  Future<List<Media>> getSeasonal({int limit = 20}) async {
    final dtos = await _client.getSeasonalAnime(limit: limit);
    return dtos.map(TenraiMapper.toMedia).toList();
  }

  @override
  Future<List<Media>> getRecommended({int limit = 20}) async => const [];

  @override
  Future<List<Media>> getRecentlyUpdated({int limit = 20}) async {
    // Tenrai might not have a dedicated airing top endpoint out of the box in our assumed schema,
    // we can fallback to seasonal which contains currently airing anime.
    final dtos = await _client.getSeasonalAnime(limit: limit);
    return dtos.map(TenraiMapper.toMedia).toList();
  }
}
