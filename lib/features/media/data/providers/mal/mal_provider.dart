import '../../../../../core/error/app_error.dart';
import '../../../domain/media.dart';
import '../../../domain/provider_capability.dart';
import '../../../domain/providers/metadata_provider.dart';
import '../../../domain/providers/provider_identity.dart';
import '../../../domain/providers/recommendation_provider.dart';
import 'mal_client.dart';
import 'mal_mapper.dart';

class MalProvider implements MetadataProvider, RecommendationProvider {
  MalProvider(this._client);

  final MalClient _client;

  static const _identity = ProviderIdentity(
    providerId: 'mal',
    displayName: 'MyAnimeList',
    capabilities: {
      ProviderCapability.search,
      ProviderCapability.metadata,
      ProviderCapability.artwork,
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
    return dtos.map(MalMapper.toMedia).toList();
  }

  @override
  Future<Media?> getMedia(String providerMediaId) async {
    final id = int.tryParse(providerMediaId);
    if (id == null) {
      throw NetworkError('MAL: invalid media ID "$providerMediaId".');
    }
    final dto = await _client.getAnime(id);
    return dto != null ? MalMapper.toMedia(dto) : null;
  }

  // ── RecommendationProvider ─────────────────────────────────────────────────

  @override
  Future<List<Media>> getTrending({int limit = 20}) async {
    final dtos = await _client.getRanking('bypopularity', limit: limit);
    return dtos.map(MalMapper.toMedia).toList();
  }

  @override
  Future<List<Media>> getPopular({int limit = 20}) async {
    final dtos = await _client.getRanking('all', limit: limit);
    return dtos.map(MalMapper.toMedia).toList();
  }

  @override
  Future<List<Media>> getSeasonal({int limit = 20}) async {
    final season = _currentMalSeason();
    final year = DateTime.now().year;
    final dtos = await _client.getSeasonal(year, season, limit: limit);
    return dtos.map(MalMapper.toMedia).toList();
  }

  @override
  Future<List<Media>> getRecommended({int limit = 20}) async => const [];

  @override
  Future<List<Media>> getRecentlyUpdated({int limit = 20}) async {
    final dtos = await _client.getRanking('airing', limit: limit);
    return dtos.map(MalMapper.toMedia).toList();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static String _currentMalSeason() {
    final month = DateTime.now().month;
    if (month >= 1 && month <= 3) return 'winter';
    if (month >= 4 && month <= 6) return 'spring';
    if (month >= 7 && month <= 9) return 'summer';
    return 'fall';
  }
}
