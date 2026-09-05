import '../../../../../features/media/domain/episode.dart';
import '../../../../../features/media/domain/media.dart';
import '../../../../../features/media/domain/providers/episode_metadata_provider.dart';
import '../../../../../features/media/domain/providers/metadata_provider.dart';
import '../../../../../features/media/domain/providers/provider_identity.dart';
import '../../../../../features/media/domain/provider_capability.dart';
import '../../../../../features/media/domain/providers/account_provider.dart';
import 'crunchyroll_client.dart';
import 'crunchyroll_mapper.dart';

class CrunchyrollMetadataProvider
    implements MetadataProvider, EpisodeMetadataProvider {
  CrunchyrollMetadataProvider(this._client, this._accountProvider);

  final CrunchyrollClient _client;
  final AccountProvider _accountProvider;

  @override
  ProviderIdentity get identity => const ProviderIdentity(
    providerId: 'crunchyroll',
    displayName: 'Crunchyroll',
    capabilities: {
      ProviderCapability.search,
      ProviderCapability.metadata,
      ProviderCapability.episodes,
      ProviderCapability.artwork,
    },
  );

  @override
  Future<List<Media>> search(String query) async {
    if (!_accountProvider.isAuthenticated) {
      return [];
    }
    final dtos = await _client.searchSeries(query);
    return dtos.map((dto) => CrunchyrollMapper.toMedia(dto, const [])).toList();
  }

  @override
  Future<Media?> getMedia(String providerMediaId) async {
    final series = await _client.getSeries(providerMediaId);
    if (series == null) return null;

    final seasonsDto = await _client.getSeasons(providerMediaId);

    return CrunchyrollMapper.toMedia(series, seasonsDto);
  }

  @override
  Future<List<Episode>> getEpisodesForSeason(String seasonId) async {
    final eps = await _client.getEpisodes(seasonId);
    return CrunchyrollMapper.toEpisodes(eps, fallbackSeasonId: seasonId);
  }

  @override
  Future<List<Episode>> getEpisodes(String providerMediaId) async {
    final seasons = await _client.getSeasons(providerMediaId);
    final episodes = <Episode>[];
    for (final season in seasons) {
      final eps = await _client.getEpisodes(season.id);
      episodes.addAll(
        CrunchyrollMapper.toEpisodes(eps, fallbackSeasonId: season.id),
      );
    }
    return episodes;
  }

  @override
  Future<Episode?> getEpisode(String providerMediaId, int episodeNumber) async {
    final all = await getEpisodes(providerMediaId);
    for (final ep in all) {
      if (ep.episodeNumber == episodeNumber) return ep;
    }
    return null;
  }

  @override
  Future<Episode?> getEpisodeById(String episodeId) async {
    final ep = await _client.getEpisode(episodeId);
    if (ep == null) return null;
    return CrunchyrollMapper.toEpisodes([ep]).firstOrNull;
  }
}
