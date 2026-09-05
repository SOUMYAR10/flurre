import 'package:drift/drift.dart';

import '../../../../data/database/app_database.dart';
import '../../../../data/database/daos/library_dao.dart';
import '../../../../data/database/daos/media_dao.dart';
import '../../../../data/database/daos/watch_progress_dao.dart';
import '../../domain/models/media_list_entry.dart';
import '../../domain/services/anilist_import_service.dart';
import '../../domain/watch_progress.dart';
import '../providers/anilist/anilist_account_provider.dart';

class DefaultAnilistImportService implements AnilistImportService {
  DefaultAnilistImportService({
    required this.provider,
    this.mediaDao,
    this.libraryDao,
    this.watchProgressDao,
  });

  final AnilistAccountProvider provider;
  final MediaDao? mediaDao;
  final LibraryDao? libraryDao;
  final WatchProgressDao? watchProgressDao;

  @override
  Future<List<MediaListEntry>> fetchData() async {
    return provider.readWatchlist();
  }

  @override
  Future<AnilistImportResult> importData(
    List<MediaListEntry> data, {
    bool overwrite = false,
  }) async {
    int importedWatchlist = 0;
    int importedEpisodes = 0;
    final errors = <String>[];

    Future<void> runImport() async {
      for (final entry in data) {
        try {
          if (libraryDao != null && mediaDao != null) {
            final cid = await mediaDao!.getCanonicalId(
              'anilist',
              entry.providerMediaId,
            );
            final mediaId = cid ?? 'anilist:${entry.providerMediaId}';

            if (cid == null) {
              final fallbackTitle = entry.title?.trim().isNotEmpty == true
                  ? entry.title!.trim()
                  : entry.providerMediaId;

              await mediaDao!.upsertMedia(
                MediaCacheTableCompanion.insert(
                  id: mediaId,
                  title: fallbackTitle,
                  updatedAt: DateTime.now().toUtc(),
                  cachedAt: DateTime.now().toUtc(),
                ),
              );

              if (entry.posterUrl != null) {
                await mediaDao!.insertArtwork(
                  ArtworksTableCompanion.insert(
                    mediaId: mediaId,
                    type: 'poster',
                    source: entry.posterUrl!,
                    providerHint: const Value('anilist'),
                  ),
                );
              }

              await mediaDao!.upsertProviderId(
                ProviderIdsTableCompanion.insert(
                  entityType: 'media',
                  entityId: mediaId,
                  provider: 'anilist',
                  providerSpecificId: entry.providerMediaId,
                  url: Value(
                    'https://anilist.co/anime/${entry.providerMediaId}',
                  ),
                ),
              );
            }

            final isInWatchlist =
                entry.status == MediaListStatus.watching ||
                entry.status == MediaListStatus.planning ||
                entry.status == MediaListStatus.rewatching ||
                entry.status == MediaListStatus.paused;

            final companion = LibraryItemsTableCompanion.insert(
              mediaId: mediaId,
              addedAt: entry.startedAt ?? DateTime.now().toUtc(),
              updatedAt: DateTime.now().toUtc(),
              isInWatchlist: Value(isInWatchlist),
            );

            if (overwrite) {
              await libraryDao!.upsertLibraryItem(companion);
            } else {
              await libraryDao!.upsertLibraryItem(companion);
            }
            importedWatchlist++;

            if (watchProgressDao != null &&
                entry.episodesWatched != null &&
                entry.episodesWatched! > 0) {
              final ep = entry.episodesWatched!;
              await watchProgressDao!.upsertProgress(
                WatchProgressTableCompanion.insert(
                  mediaId: mediaId,
                  episodeId: '${mediaId}_ep_$ep',
                  positionSeconds: 0,
                  completionState: WatchCompletionState.completed.name,
                  lastWatchedAt: entry.completedAt ?? DateTime.now().toUtc(),
                  episodeNumber: Value(ep.toDouble()),
                ),
              );
              importedEpisodes += ep;
            }
          }
        } catch (e) {
          errors.add('AniList entry ${entry.providerMediaId}: $e');
        }
      }
    }

    if (mediaDao != null) {
      await mediaDao!.transaction(() async {
        await runImport();
      });
    } else {
      await runImport();
    }

    return AnilistImportResult(
      importedWatchlistItems: importedWatchlist,
      importedEpisodes: importedEpisodes,
      errors: errors,
    );
  }
}
