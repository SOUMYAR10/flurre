import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/di/database_providers.dart';
import '../../media/domain/models/playlist.dart';
import '../../media/di/media_providers.dart';

sealed class PlaylistsState {
  const PlaylistsState();
}

class PlaylistsLoading extends PlaylistsState {
  const PlaylistsLoading();
}

class PlaylistsLoaded extends PlaylistsState {
  const PlaylistsLoaded({required this.playlists});
  final List<Playlist> playlists;
}

class PlaylistsError extends PlaylistsState {
  const PlaylistsError({required this.message});
  final String message;
}

final playlistsNotifierProvider =
    NotifierProvider<PlaylistsNotifier, PlaylistsState>(PlaylistsNotifier.new);

class PlaylistsNotifier extends Notifier<PlaylistsState> {
  @override
  PlaylistsState build() {
    // Start loading asynchronously but return loading state immediately
    // The state will be updated when _load() completes
    _load().ignore();
    return const PlaylistsLoading();
  }

  Future<void> _load() async {
    try {
      final playlistDao = ref.read(playlistDaoProvider);
      final metadataRepo = ref.read(metadataRepositoryProvider);

      final dbPlaylists = await playlistDao.getPlaylistsWithMedia();
      final results = <Playlist>[];

      for (final p in dbPlaylists) {
        final items = <PlaylistItem>[];
        for (final row in p.items) {
          final parts = _parseInternalId(row.id);
          if (parts == null) continue;

          try {
            final resolved = await metadataRepo.getMedia(
              parts.$1,
              parts.$2,
              allowRefresh: false,
            );
            if (resolved != null) {
              items.add(
                PlaylistItem(
                  media: resolved,
                  position: 0,
                  addedAt: DateTime.now(),
                ),
              );
            }
          } catch (_) {}
        }

        results.add(
          Playlist(
            id: p.playlist.id,
            name: p.playlist.name,
            description: p.playlist.description,
            provider: p.playlist.provider,
            providerPlaylistId: p.playlist.providerPlaylistId,
            updatedAt: p.playlist.updatedAt,
            items: items,
          ),
        );
      }

      state = PlaylistsLoaded(playlists: results);
    } catch (e) {
      state = PlaylistsError(message: 'Failed to load playlists: $e');
    }
  }

  (String, String)? _parseInternalId(String internalId) {
    final idx = internalId.indexOf(':');
    if (idx == -1 || idx == internalId.length - 1) return null;
    return (internalId.substring(0, idx), internalId.substring(idx + 1));
  }

  Future<void> retry() async {
    state = const PlaylistsLoading();
    await _load();
  }
}
