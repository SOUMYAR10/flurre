import '../media.dart';

class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    this.description,
    required this.provider,
    required this.providerPlaylistId,
    required this.updatedAt,
    this.items = const [],
  });

  /// Stable Flurre-internal playlist ID.
  final String id;

  /// User-defined name of the playlist.
  final String name;

  /// Optional description.
  final String? description;

  /// The provider this playlist originated from (e.g. 'crunchyroll').
  final String provider;

  /// The provider's original ID for this playlist.
  final String providerPlaylistId;

  /// Last modification date.
  final DateTime updatedAt;

  /// Items in this playlist. May be empty if not loaded.
  final List<PlaylistItem> items;
}

class PlaylistItem {
  const PlaylistItem({
    required this.media,
    required this.position,
    required this.addedAt,
  });

  /// The canonical media object.
  final Media media;

  /// 0-indexed position within the playlist.
  final int position;

  /// When this item was added.
  final DateTime addedAt;
}
