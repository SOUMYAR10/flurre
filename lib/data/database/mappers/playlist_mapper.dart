import '../../../features/media/domain/models/playlist.dart';
import '../../../features/media/domain/media.dart';
import '../app_database.dart';

class PlaylistMapper {
  static Playlist toDomain({
    required PlaylistData playlist,
    List<PlaylistItem> items = const [],
  }) {
    return Playlist(
      id: playlist.id,
      name: playlist.name,
      description: playlist.description,
      provider: playlist.provider,
      providerPlaylistId: playlist.providerPlaylistId,
      updatedAt: playlist.updatedAt,
      items: items,
    );
  }

  static PlaylistItem itemToDomain({
    required PlaylistItemData itemData,
    required Media media,
  }) {
    return PlaylistItem(
      media: media,
      position: itemData.position,
      addedAt: itemData.addedAt,
    );
  }
}
