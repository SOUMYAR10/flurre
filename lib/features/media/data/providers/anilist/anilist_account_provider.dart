import '../../../domain/models/account_user.dart';
import '../../../domain/models/media_list_entry.dart';
import '../../../domain/models/watch_progress_entry.dart';
import '../../../domain/provider_capability.dart';
import '../../../domain/providers/account_provider.dart';
import '../../../domain/providers/provider_identity.dart';
import 'anilist_auth_client.dart';
import 'anilist_client.dart';

class AnilistAccountProvider implements AccountProvider {
  AnilistAccountProvider({
    required this.authClient,
    required this.apiClient,
  });

  final AnilistAuthClient authClient;
  final AnilistClient apiClient;

  @override
  ProviderIdentity get identity => const ProviderIdentity(
        providerId: 'anilist',
        displayName: 'AniList',
        capabilities: {
          ProviderCapability.listRead,
        },
      );

  @override
  bool get isAuthenticated {
    // Synchronous check is not possible with secure storage. We have to assume
    // connected if we have a token (checked async). This getter is a flaw in the interface
    // for async token storage, but we can do a best-effort or let callers use `currentUser`.
    // Returning true optimistically, caller must handle null currentUser.
    return true; 
  }

  @override
  Future<AccountUser?> get currentUser async {
    final token = await authClient.getAccessToken();
    if (token == null) return null;

    try {
      final viewer = await apiClient.getViewer(token);
      if (viewer == null) return null;
      
      final avatarMap = viewer['avatar'] as Map<String, dynamic>?;
      final avatarUrl = avatarMap?['large'] as String?;

      return AccountUser(
        providerId: 'anilist',
        userId: viewer['id'].toString(),
        displayName: viewer['name'] as String,
        avatarUrl: avatarUrl,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> disconnect() async {
    await authClient.disconnect();
  }

  Future<void> connect() async {
    await authClient.connect();
  }

  @override
  Future<List<MediaListEntry>> readWatchlist() async {
    final token = await authClient.getAccessToken();
    if (token == null) return const [];
    
    final user = await currentUser;
    if (user == null) return const [];
    final userId = int.parse(user.userId);

    final entries = <MediaListEntry>[];
    int chunk = 1;
    bool hasNext = true;

    while (hasNext) {
      final data = await apiClient.getMediaListCollection(userId, token, chunk: chunk);
      if (data == null) break;

      hasNext = data['hasNextChunk'] == true;
      final lists = data['lists'] as List<dynamic>? ?? [];

      for (final list in lists) {
        if (list is! Map<String, dynamic>) continue;
        // final listName = list['name'] as String?;
        final items = list['entries'] as List<dynamic>? ?? [];

        for (final item in items) {
          if (item is! Map<String, dynamic>) continue;
          
          final media = item['media'] as Map<String, dynamic>?;
          if (media == null) continue;
          
          final mediaId = media['id'].toString();
          final titleObj = media['title'] as Map<String, dynamic>?;
          final title = titleObj?['romaji'] ?? titleObj?['english'] ?? mediaId;
          
          final coverImageObj = media['coverImage'] as Map<String, dynamic>?;
          final posterUrl = coverImageObj?['large'] as String?;

          final statusStr = item['status'] as String?;
          final progress = item['progress'] as int? ?? 0;
          final score = (item['score'] as num?)?.toDouble() ?? 0.0;
          
          final startedAtObj = item['startedAt'] as Map<String, dynamic>?;
          final completedAtObj = item['completedAt'] as Map<String, dynamic>?;
          
          DateTime? startedAt = _parseDate(startedAtObj);
          DateTime? completedAt = _parseDate(completedAtObj);
          
          entries.add(MediaListEntry(
            providerId: 'anilist',
            providerMediaId: mediaId,
            title: title as String,
            status: _mapStatus(statusStr),
            episodesWatched: progress,
            score: score,
            posterUrl: posterUrl,
            startedAt: startedAt,
            completedAt: completedAt,
          ));
        }
      }
      chunk++;
    }

    return entries;
  }
  
  DateTime? _parseDate(Map<String, dynamic>? obj) {
    if (obj == null) return null;
    final y = obj['year'] as int?;
    final m = obj['month'] as int?;
    final d = obj['day'] as int?;
    if (y != null && m != null && d != null) {
      return DateTime.utc(y, m, d);
    }
    return null;
  }

  MediaListStatus _mapStatus(String? status) {
    switch (status) {
      case 'CURRENT':
        return MediaListStatus.watching;
      case 'COMPLETED':
        return MediaListStatus.completed;
      case 'PAUSED':
        return MediaListStatus.paused;
      case 'DROPPED':
        return MediaListStatus.dropped;
      case 'PLANNING':
        return MediaListStatus.planning;
      case 'REPEATING':
        return MediaListStatus.rewatching;
      default:
        return MediaListStatus.planning;
    }
  }

  @override
  Future<void> writeWatchlistEntry(MediaListEntry entry) async {
    throw UnimplementedError('listWrite capability not declared');
  }

  @override
  Future<WatchProgressEntry?> readProgress(String providerMediaId) async {
    throw UnimplementedError('progressRead capability not declared');
  }

  @override
  Future<void> writeProgress(WatchProgressEntry progress) async {
    throw UnimplementedError('progressWrite capability not declared');
  }
}
