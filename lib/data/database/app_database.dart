import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/utils/constants.dart';

part 'app_database.g.dart';

/// Drift database for Flurre.
///
/// Empty at this phase — table definitions and DAOs will be added
/// during the local-database phase (Phase 4).
@DriftDatabase(tables: [])
class AppDatabase extends _$AppDatabase {
  AppDatabase._() : super(_openConnection());

  static final AppDatabase instance = AppDatabase._();

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: AppConstants.databaseName);
  }
}