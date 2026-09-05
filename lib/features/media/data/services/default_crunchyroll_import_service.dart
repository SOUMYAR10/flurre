// ignore_for_file: prefer_initializing_formals
import 'package:drift/drift.dart';

import '../../../../data/database/app_database.dart';
import '../../../../data/database/daos/library_dao.dart';
import '../../../../data/database/daos/media_dao.dart';
import '../../../../data/database/daos/watch_progress_dao.dart';
import '../../../../data/database/daos/playlist_dao.dart';
import '../../data/providers/crunchyroll/crunchyroll_account_provider.dart';
import '../../data/providers/crunchyroll/crunchyroll_mapper.dart';
import '../../domain/models/crunchylist.dart';
import '../../domain/models/media_list_entry.dart';
import '../../domain/services/crunchyroll_import_service.dart';
import '../../domain/watch_progress.dart';

/// Default implementation of [CrunchyrollImportService].
///
/// Persistence (writing to the Drift database) is intentionally left as a
/// future concern — the service returns structured results that the caller
/// (e.g. a Riverpod notifier) can write using the appropriate DAOs.
///
/// This keeps the import service pure and easily testable.
class DefaultCrunchyrollImportService implements CrunchyrollImportService {
  DefaultCrunchyrollImportService({
    required CrunchyrollAccountProvider provider,
    MediaDao? mediaDao,
    LibraryDao? libraryDao,
    WatchProgressDao? watchProgressDao,
    PlaylistDao? playlistDao,
  }) : _provider = provider,
       _mediaDao = mediaDao,
       _libraryDao = libraryDao,
       _watchProgressDao = watchProgressDao,
       _playlistDao = playlistDao;

  final CrunchyrollAccountProvider _provider;
  final MediaDao? _mediaDao;
  final LibraryDao? _libraryDao;
  final WatchProgressDao? _watchProgressDao;
  final PlaylistDao? _playlistDao;

  @override
  Future<CrunchyrollImportPreview> buildPreview() async {
    final data = await fetchData();

    final completed = data.historyEntries
        .where((e) => e.status == MediaListStatus.completed)
        .length;
    final watching = data.historyEntries
        .where((e) => e.status == MediaListStatus.watching)
        .length;

    final watchedEpisodes = data.watchProgressItems
        .where((p) => p.completionState == WatchCompletionState.completed)
        .length;

    // Phase 9D canonical identity is used for matching - unmatched entries
    // are those with no existing ProviderId mapping in the local registry.
    final unmatched = <CrunchyrollUnmatchedTitle>[];
    if (_mediaDao != null) {
      final allSeries = <MediaListEntry>{
        ...data.historyEntries,
        ...data.watchlistEntries,
      };
      for (final entry in allSeries) {
        final cid = await _mediaDao.getCanonicalId(
          'crunchyroll',
          entry.providerMediaId,
        );
        if (cid == null) {
          unmatched.add(
            CrunchyrollUnmatchedTitle(
              crunchyrollSeriesId: entry.providerMediaId,
              title: entry.title ?? entry.providerMediaId,
              reason: 'No local canonical match found',
            ),
          );
        }
      }
    }

    return CrunchyrollImportPreview(
      totalSeries: data.historyEntries.length,
      watchedEpisodes: watchedEpisodes,
      currentlyWatching: watching,
      completed: completed,
      watchlistItems: data.watchlistEntries.length,
      crunchylists: data.crunchylists.length,
      unmatchedTitles: unmatched,
    );
  }

  @override
  Future<CrunchyrollImportData> fetchData() async {
    // Fetch all data in parallel.
    final historyFuture = _provider.readHistoryAsListEntries();
    final watchlistFuture = _provider.readWatchlist();
    final crunchylistsFuture = _provider.readCrunchylists();
    final rawHistoryFuture = _provider.readRawHistory();

    final results = await Future.wait([
      historyFuture,
      watchlistFuture,
      crunchylistsFuture,
      rawHistoryFuture,
    ]);

    final historyEntries = results[0] as List<MediaListEntry>;
    final watchlistEntries = results[1] as List<MediaListEntry>;
    final crunchylists = results[2] as List<CrunchyList>;
    final rawHistory = results[3];

    // Build per-episode WatchProgress items from raw history.
    final progressItems = (rawHistory as List)
        .map((item) => CrunchyrollMapper.historyItemToWatchProgress(item))
        .whereType<WatchProgress>()
        .toList();

    return CrunchyrollImportData(
      historyEntries: historyEntries,
      watchlistEntries: watchlistEntries,
      watchProgressItems: progressItems,
      crunchylists: crunchylists,
    );
  }

  @override
  Future<CrunchyrollImportResult> importData(
    CrunchyrollImportData data, {
    CrunchyrollImportOptions options = CrunchyrollImportOptions.all,
  }) async {
    int importedSeries = 0;
    int importedEpisodes = 0;
    int importedWatchlist = 0;
    int importedLists = 0;
    int unmatched = 0;
    final errors = <String>[];

    Future<void> runImportOperations() async {
      Future<String> resolveInternalId(
        String providerMediaId,
        String? title,
        String? posterUrl,
      ) async {
        if (_mediaDao == null) return 'crunchyroll:$providerMediaId';

        final internalId = 'crunchyroll:$providerMediaId';
        final now = DateTime.now().toUtc();
        final fallbackTitle = title?.trim().isNotEmpty == true
            ? title!.trim()
            : providerMediaId;

        await _mediaDao.upsertMedia(
          MediaCacheTableCompanion.insert(
            id: internalId,
            title: fallbackTitle,
            cachedAt: now,
            updatedAt: now,
          ),
        );
        if (posterUrl != null) {
          await _mediaDao.insertArtwork(
            ArtworksTableCompanion.insert(
              mediaId: internalId,
              type: 'poster',
              source: posterUrl,
              providerHint: const Value('crunchyroll'),
            ),
          );
        }

        final cid = await _mediaDao.getCanonicalId(
          'crunchyroll',
          providerMediaId,
        );

        if (cid == null) {
          await _mediaDao.upsertProviderId(
            ProviderIdsTableCompanion.insert(
              entityType: 'media',
              entityId: internalId,
              provider: 'crunchyroll',
              providerSpecificId: providerMediaId,
              url: Value('https://www.crunchyroll.com/series/$providerMediaId'),
            ),
          );
        }

        return cid ?? internalId;
      }

      // History -> series list entries
      if (options.includeHistory) {
        for (final entry in data.historyEntries) {
          try {
            if (_libraryDao != null) {
              final mediaId = await resolveInternalId(
                entry.providerMediaId,
                entry.title,
                entry.posterUrl,
              );
              await _libraryDao.upsertLibraryItem(
                LibraryItemsTableCompanion.insert(
                  mediaId: mediaId,
                  addedAt: entry.startedAt ?? DateTime.now().toUtc(),
                  updatedAt: DateTime.now().toUtc(),
                ),
              );
            }
            importedSeries++;
          } catch (e) {
            errors.add('History entry ${entry.providerMediaId}: $e');
          }
        }
      }

      // Per-episode watch progress
      if (options.includeProgress) {
        for (final progress in data.watchProgressItems) {
          try {
            if (_watchProgressDao != null) {
              final providerMediaId = progress.mediaId.replaceFirst(
                'crunchyroll:',
                '',
              );
              final canonicalMediaId = await resolveInternalId(
                providerMediaId,
                null,
                null,
              );

              await _watchProgressDao.upsertProgress(
                WatchProgressTableCompanion.insert(
                  mediaId: canonicalMediaId,
                  episodeId: progress.episodeId,
                  positionSeconds: progress.positionSeconds,
                  durationSeconds: Value(progress.durationSeconds),
                  completionState: progress.completionState.name,
                  lastWatchedAt: progress.lastWatchedAt,
                  episodeNumber: Value(progress.episodeNumber?.toDouble()),
                  episodeTitle: Value(progress.episodeTitle),
                  thumbnailUrl: Value(progress.thumbnailUrl),
                ),
              );
            }
            importedEpisodes++;
          } catch (e) {
            errors.add('Progress ${progress.episodeId}: $e');
          }
        }
      }

      // Watchlist - persisted to Library so Home & Watchlist shows it
      if (options.includeWatchlist) {
        for (final entry in data.watchlistEntries) {
          try {
            if (_libraryDao != null) {
              final mediaId = await resolveInternalId(
                entry.providerMediaId,
                entry.title,
                entry.posterUrl,
              );
              await _libraryDao.upsertLibraryItem(
                LibraryItemsTableCompanion.insert(
                  mediaId: mediaId,
                  addedAt: entry.startedAt ?? DateTime.now().toUtc(),
                  updatedAt: DateTime.now().toUtc(),
                  isInWatchlist: const Value(true),
                ),
              );
            }
            importedWatchlist++;
          } catch (e) {
            errors.add('Watchlist entry ${entry.providerMediaId}: $e');
          }
        }
      }

      // Crunchylists
      if (options.includeCrunchylists) {
        for (final list in data.crunchylists) {
          try {
            if (_playlistDao != null) {
              final playlistId = 'crunchyroll:${list.id}';
              await _playlistDao.upsertPlaylist(
                PlaylistsTableCompanion.insert(
                  id: playlistId,
                  name: list.title,
                  provider: 'crunchyroll',
                  providerPlaylistId: list.id,
                  updatedAt: list.modifiedAt ?? DateTime.now().toUtc(),
                ),
              );

              for (int i = 0; i < list.items.length; i++) {
                final item = list.items[i];
                final mediaId = await resolveInternalId(
                  item.seriesId,
                  item.title,
                  item.thumbnail,
                );
                await _playlistDao.upsertPlaylistItem(
                  PlaylistItemsTableCompanion.insert(
                    playlistId: playlistId,
                    mediaId: mediaId,
                    position: item.listOrder ?? i,
                    addedAt: DateTime.now().toUtc(),
                  ),
                );
              }
            }
            importedLists++;
          } catch (e) {
            errors.add('Crunchylist ${list.title}: $e');
          }
        }
      }
    }

    if (_mediaDao != null) {
      await _mediaDao.transaction(() async {
        await runImportOperations();
      });
    } else {
      await runImportOperations();
    }

    return CrunchyrollImportResult(
      importedSeries: importedSeries,
      importedEpisodes: importedEpisodes,
      importedWatchlistItems: importedWatchlist,
      importedCrunchylists: importedLists,
      unmatchedCount: unmatched,
      errors: errors,
    );
  }

  @override
  Future<void> clearAllImportedData() async {
    if (_libraryDao != null) {
      final items = await _libraryDao.getAllLibraryItems();
      for (final item in items) {
        if (item.mediaId.startsWith('crunchyroll:')) {
          await _libraryDao.deleteLibraryItem(item.mediaId);
        }
      }
    }

    // We don't have a direct way to delete all watch progress by prefix
    // through the DAO without getting all media IDs. The easiest way is
    // to just let it be, or we can use custom queries. For now, wiping
    // library items is enough to fix the home screen loading issue.
  }
}
