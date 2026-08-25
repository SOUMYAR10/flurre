import 'package:drift/drift.dart';

/// Persists season metadata for a media title.
///
/// Season provider IDs are in [ProviderIdsTable] (entityType = 'season').
@DataClassName('SeasonData')
class SeasonsTable extends Table {
  @override
  String get tableName => 'seasons';

  /// Stable Flurre-internal season identifier.
  TextColumn get id => text()();

  /// Parent media Flurre-internal ID.
  TextColumn get mediaId => text()();

  /// 1-based season number.
  IntColumn get seasonNumber => integer()();

  TextColumn get title => text().nullable()();
  IntColumn get episodeCount => integer().nullable()();

  DateTimeColumn get cachedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
