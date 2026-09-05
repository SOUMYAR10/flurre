import 'package:flurre/data/database/daos/library_dao.dart';
import 'package:flurre/data/database/daos/media_dao.dart';
import 'package:flurre/data/database/app_database.dart';
import 'package:drift/drift.dart';

import '../../domain/models/media_list_entry.dart';
import '../../domain/services/mal_import_service.dart';
import '../providers/mal/mal_provider.dart';

class DefaultMalImportService implements MalImportService {
  DefaultMalImportService({
    required this.provider,
    required this.mediaDao,
    required this.libraryDao,
  });

  final MalProvider provider;
  final MediaDao? mediaDao;
  final LibraryDao? libraryDao;

  @override
  Future<List<MediaListEntry>> fetchData() async {
    return provider.readWatchlist();
  }

  @override
  Future<MalImportResult> importData(
    List<MediaListEntry> data, {
    bool overwrite = false,
  }) async {
    int importedWatchlist = 0;
    final errors = <String>[];

    Future<void> runImport() async {
      for (final entry in data) {
        try {
          if (libraryDao != null && mediaDao != null) {
            // Check for canonical ID to merge with Crunchyroll
            final cid = await mediaDao!.getCanonicalId(
              'mal',
              entry.providerMediaId,
            );

            final mediaId = cid ?? 'mal:${entry.providerMediaId}';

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
              await mediaDao!.upsertProviderId(
                ProviderIdsTableCompanion.insert(
                  entityType: 'media',
                  entityId: mediaId,
                  provider: 'mal',
                  providerSpecificId: entry.providerMediaId,
                ),
              );
            }

            final companion = LibraryItemsTableCompanion.insert(
              mediaId: mediaId,
              addedAt: entry.startedAt ?? DateTime.now().toUtc(),
              updatedAt: DateTime.now().toUtc(),
              isInWatchlist: const Value(true),
            );

            if (overwrite) {
              await libraryDao!.upsertLibraryItem(companion);
            } else {
              await libraryDao!.upsertLibraryItem(companion);
            }
          }
          importedWatchlist++;
        } catch (e) {
          errors.add('MAL entry ${entry.providerMediaId}: $e');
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

    return MalImportResult(
      importedWatchlistItems: importedWatchlist,
      errors: errors,
    );
  }
}
