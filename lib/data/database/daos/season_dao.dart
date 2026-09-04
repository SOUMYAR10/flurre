import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/episodes_table.dart';
import '../tables/seasons_table.dart';

part 'season_dao.g.dart';

/// Data-access object for seasons and episodes.
///
/// Returns raw Drift row types. Callers use [SeasonMapper] and
/// [EpisodeMapper] to convert to and from domain models.
@DriftAccessor(tables: [SeasonsTable, EpisodesTable])
class SeasonDao extends DatabaseAccessor<AppDatabase> with _$SeasonDaoMixin {
  SeasonDao(super.db);

  // ── Seasons ───────────────────────────────────────────────────────────────

  Future<List<SeasonData>> getSeasonsForMedia(String mediaId) {
    return (select(seasonsTable)
          ..where((t) => t.mediaId.equals(mediaId))
          ..orderBy([(t) => OrderingTerm.asc(t.seasonNumber)]))
        .get();
  }

  Future<SeasonData?> getSeasonById(String id) {
    return (select(
      seasonsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertSeason(SeasonsTableCompanion entry) {
    return into(seasonsTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteSeasonById(String id) {
    return (delete(seasonsTable)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteSeasonsForMedia(String mediaId) {
    return (delete(seasonsTable)..where((t) => t.mediaId.equals(mediaId))).go();
  }

  // ── Episodes ──────────────────────────────────────────────────────────────

  Future<List<EpisodeData>> getEpisodesForMedia(String mediaId) {
    return (select(episodesTable)
          ..where((t) => t.mediaId.equals(mediaId))
          ..orderBy([(t) => OrderingTerm.asc(t.episodeNumber)]))
        .get();
  }

  Future<List<EpisodeData>> getEpisodesForSeason(String seasonId) {
    return (select(episodesTable)
          ..where((t) => t.seasonId.equals(seasonId))
          ..orderBy([(t) => OrderingTerm.asc(t.episodeNumber)]))
        .get();
  }

  Future<EpisodeData?> getEpisodeById(String id) {
    return (select(
      episodesTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertEpisode(EpisodesTableCompanion entry) {
    return into(episodesTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteEpisodeById(String id) {
    return (delete(episodesTable)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteEpisodesForMedia(String mediaId) {
    return (delete(
      episodesTable,
    )..where((t) => t.mediaId.equals(mediaId))).go();
  }
}
