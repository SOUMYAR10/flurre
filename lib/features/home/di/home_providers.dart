import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/di/database_providers.dart';
import '../../media/di/media_providers.dart';
import '../../media/domain/repositories/home_repository.dart';
import '../data/drift_home_repository.dart';

/// [HomeRepository] backed by the recommendation + metadata repositories
/// and local database DAOs.
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return DriftHomeRepository(
    recommendationRepository: ref.watch(recommendationRepositoryProvider),
    metadataRepository: ref.watch(metadataRepositoryProvider),
    watchProgressDao: ref.watch(watchProgressDaoProvider),
    libraryDao: ref.watch(libraryDaoProvider),
    mediaDao: ref.watch(mediaDaoProvider),
  );
});
