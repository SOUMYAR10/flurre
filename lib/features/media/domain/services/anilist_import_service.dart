import '../models/media_list_entry.dart';

class AnilistImportResult {
  const AnilistImportResult({
    required this.importedWatchlistItems,
    required this.importedEpisodes,
    required this.errors,
  });

  final int importedWatchlistItems;
  final int importedEpisodes;
  final List<String> errors;
}

abstract interface class AnilistImportService {
  Future<List<MediaListEntry>> fetchData();

  /// Processes raw lists into the Flurre database.
  ///
  /// If [overwrite] is true, existing library items will be updated with
  /// the imported data. Otherwise, existing items are skipped.
  Future<AnilistImportResult> importData(
    List<MediaListEntry> data, {
    bool overwrite = false,
  });
}
