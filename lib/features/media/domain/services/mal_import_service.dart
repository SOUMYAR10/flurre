import '../models/media_list_entry.dart';

class MalImportResult {
  const MalImportResult({
    required this.importedWatchlistItems,
    this.errors = const [],
  });

  final int importedWatchlistItems;
  final List<String> errors;

  bool get hasErrors => errors.isNotEmpty;
}

abstract interface class MalImportService {
  Future<List<MediaListEntry>> fetchData();

  /// Processes raw lists into the Flurre database.
  ///
  /// If [overwrite] is true, existing library items will be updated with
  /// the imported data. Otherwise, existing items are skipped.
  Future<MalImportResult> importData(
    List<MediaListEntry> data, {
    bool overwrite = false,
  });
}
