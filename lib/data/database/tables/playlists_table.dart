import 'package:drift/drift.dart';

/// Represents a custom user list/playlist imported from a provider
/// or created locally.
@DataClassName('PlaylistData')
class PlaylistsTable extends Table {
  @override
  String get tableName => 'playlists';

  /// Stable Flurre-internal playlist ID (e.g. 'crunchyroll:1234').
  TextColumn get id => text()();

  /// User-defined name of the playlist.
  TextColumn get name => text()();

  /// Optional description.
  TextColumn get description => text().nullable()();

  /// The provider this playlist originated from (e.g. 'crunchyroll').
  TextColumn get provider => text()();

  /// The provider's original ID for this playlist.
  TextColumn get providerPlaylistId => text()();

  /// Last modification date.
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
