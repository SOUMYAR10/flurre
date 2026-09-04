import '../../../../../core/error/app_error.dart';
import '../../../domain/media.dart';
import '../../../domain/provider_capability.dart';
import '../../../domain/providers/account_provider.dart';
import '../../../domain/providers/metadata_provider.dart';
import '../../../domain/providers/provider_identity.dart';
import '../../../domain/providers/recommendation_provider.dart';
import '../../../domain/models/account_user.dart';
import '../../../domain/models/media_list_entry.dart';
import '../../../domain/models/watch_progress_entry.dart';
import 'mal_client.dart';
import 'mal_mapper.dart';

class MalProvider
    implements MetadataProvider, RecommendationProvider, AccountProvider {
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
      ProviderCapability.account,
      ProviderCapability.accountRead,
      ProviderCapability.accountWrite,
      ProviderCapability.listRead,
      ProviderCapability.listWrite,
      ProviderCapability.progressRead,
      ProviderCapability.progressWrite,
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

  // ── AccountProvider ───────────────────────────────────────────────────────

  @override
  bool get isAuthenticated => _client.auth?.isAuthenticated ?? false;

  @override
  Future<AccountUser?> get currentUser async {
    final user = await _client.getCurrentUser();
    if (user == null) return null;
    return AccountUser(
      providerId: 'mal',
      userId: user.id.toString(),
      displayName: user.name,
      avatarUrl: user.picture,
    );
  }

  Future<void> connect() async {
    await _client.auth?.login();
  }

  @override
  Future<void> disconnect() async {
    await _client.auth?.logout();
  }

  @override
  Future<List<MediaListEntry>> readWatchlist() async {
    final entries = await _client.getUserAnimeList();
    return entries.map((e) {
      MediaListStatus status = MediaListStatus.planning;
      switch (e.listStatus.status) {
        case 'watching':
          status = MediaListStatus.watching;
          break;
        case 'completed':
          status = MediaListStatus.completed;
          break;
        case 'on_hold':
          status = MediaListStatus.paused;
          break;
        case 'dropped':
          status = MediaListStatus.dropped;
          break;
        case 'plan_to_watch':
          status = MediaListStatus.planning;
          break;
      }
      return MediaListEntry(
        providerId: 'mal',
        providerMediaId: e.node.id.toString(),
        status: status,
        score: e.listStatus.score?.toDouble(),
        episodesWatched: e.listStatus.numEpisodesWatched,
        title: e.node.title,
      );
    }).toList();
  }

  @override
  Future<void> writeWatchlistEntry(MediaListEntry entry) async {
    final id = int.tryParse(entry.providerMediaId);
    if (id == null) return;

    String? status;
    switch (entry.status) {
      case MediaListStatus.watching:
        status = 'watching';
        break;
      case MediaListStatus.completed:
        status = 'completed';
        break;
      case MediaListStatus.paused:
        status = 'on_hold';
        break;
      case MediaListStatus.dropped:
        status = 'dropped';
        break;
      case MediaListStatus.planning:
        status = 'plan_to_watch';
        break;
      case MediaListStatus.rewatching:
        status = 'watching';
        break;
    }

    await _client.updateListStatus(
      id,
      status: status,
      score: entry.score?.toInt(),
      numWatchedEpisodes: entry.episodesWatched,
      isRewatching: entry.status == MediaListStatus.rewatching ? true : null,
    );
  }

  @override
  Future<WatchProgressEntry?> readProgress(String providerMediaId) async {
    final watchlist = await readWatchlist();
    final entry = watchlist
        .where((e) => e.providerMediaId == providerMediaId)
        .firstOrNull;
    if (entry == null) return null;
    return WatchProgressEntry(
      providerId: 'mal',
      providerMediaId: entry.providerMediaId,
      episodesWatched: entry.episodesWatched ?? 0,
      score: entry.score,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> writeProgress(WatchProgressEntry progress) async {
    final id = int.tryParse(progress.providerMediaId);
    if (id == null) return;
    await _client.updateListStatus(
      id,
      numWatchedEpisodes: progress.episodesWatched,
      score: progress.score?.toInt(),
    );
  }
}
