import '../../../../../core/error/app_error.dart';
import '../../../domain/episode.dart';
import '../../../domain/media.dart';
import '../../../domain/provider_capability.dart';
import '../../../domain/providers/episode_metadata_provider.dart';
import '../../../domain/providers/metadata_provider.dart';
import '../../../domain/providers/provider_identity.dart';
import '../../../domain/providers/recommendation_provider.dart';
import 'anilist_client.dart';
import 'anilist_mapper.dart';

/// AniList provider for Flurre.
///
/// Implements [MetadataProvider], [RecommendationProvider], and
/// [EpisodeMetadataProvider] using the public AniList GraphQL API.
///
/// No authentication is required for these operations.
/// Account/list/progress capabilities are NOT implemented here.
class AnilistProvider
    implements
        MetadataProvider,
        RecommendationProvider,
        EpisodeMetadataProvider {
  AnilistProvider(this._client);

  final AnilistClient _client;

  static const _identity = ProviderIdentity(
    providerId: 'anilist',
    displayName: 'AniList',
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
    final dtos = await _client.searchMedia(query);
    return dtos.map(AnilistMapper.toMedia).toList();
  }

  @override
  Future<Media?> getMedia(String providerMediaId) async {
    final id = int.tryParse(providerMediaId);
    if (id == null) {
      throw NetworkError('AniList: invalid media ID "$providerMediaId".');
    }
    final dto = await _client.getMedia(id);
    return dto != null ? AnilistMapper.toMedia(dto) : null;
  }

  // ── EpisodeMetadataProvider ───────────────────────────────────────────────

  @override
  Future<List<Episode>> getEpisodes(String providerMediaId) async {
    final id = int.tryParse(providerMediaId);
    if (id == null) {
      throw NetworkError('AniList: invalid media ID "$providerMediaId".');
    }
    final dto = await _client.getMedia(id);
    return dto != null ? AnilistMapper.toEpisodes(dto) : const [];
  }

  @override
  Future<List<Episode>> getEpisodesForSeason(String seasonId) async {
    return const [];
  }

  @override
  Future<Episode?> getEpisode(String providerMediaId, int episodeNumber) async {
    final episodes = await getEpisodes(providerMediaId);
    try {
      return episodes.firstWhere((e) => e.episodeNumber == episodeNumber);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Episode?> getEpisodeById(String episodeId) async {
    // AniList does not expose a single episode endpoint by episode ID in our client.
    return null;
  }

  // ── RecommendationProvider ─────────────────────────────────────────────────

  @override
  Future<List<Media>> getTrending({int limit = 20}) async {
    final dtos = await _client.getTrending(perPage: limit);
    return dtos.map(AnilistMapper.toMedia).toList();
  }

  @override
  Future<List<Media>> getPopular({int limit = 20}) async {
    final dtos = await _client.getPopular(perPage: limit);
    return dtos.map(AnilistMapper.toMedia).toList();
  }

  @override
  Future<List<Media>> getSeasonal({int limit = 20}) async {
    final season = _currentAnilistSeason();
    final year = DateTime.now().year;
    final dtos = await _client.getSeasonal(season, year, perPage: limit);
    return dtos.map(AnilistMapper.toMedia).toList();
  }

  /// Not available without authentication; returns an empty list.
  @override
  Future<List<Media>> getRecommended({int limit = 20}) async => const [];

  @override
  Future<List<Media>> getRecentlyUpdated({int limit = 20}) async {
    final dtos = await _client.getRecentlyUpdated(perPage: limit);
    return dtos.map(AnilistMapper.toMedia).toList();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Returns the AniList season string for the current calendar month.
  static String _currentAnilistSeason() {
    final month = DateTime.now().month;
    if (month >= 1 && month <= 3) return 'WINTER';
    if (month >= 4 && month <= 6) return 'SPRING';
    if (month >= 7 && month <= 9) return 'SUMMER';
    return 'FALL';
  }
}
