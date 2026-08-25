import 'package:drift/drift.dart';

/// Persists artwork URL references for a media item.
///
/// No image binary data is stored. Only source URLs/references and metadata.
@DataClassName('ArtworkData')
class ArtworksTable extends Table {
  @override
  String get tableName => 'artworks';

  IntColumn get rowId => integer().autoIncrement()();

  /// Flurre-internal media ID this artwork belongs to.
  TextColumn get mediaId => text()();

  /// Serialized [ArtworkType] enum name (e.g. 'poster', 'backdrop').
  TextColumn get type => text()();

  /// URL or provider-specific source reference. No binary data.
  TextColumn get source => text()();

  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();

  /// Optional hint indicating which provider supplied this artwork.
  TextColumn get providerHint => text().nullable()();
}
