import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/di/database_providers.dart';
import '../data/providers/anilist/anilist_client.dart';
import '../data/providers/anilist/anilist_provider.dart';
import '../data/repositories/drift_metadata_repository.dart';
import '../data/repositories/drift_recommendation_repository.dart';
import '../domain/repositories/metadata_repository.dart';
import '../domain/repositories/recommendation_repository.dart';
import '../domain/services/metadata_search_orchestrator.dart';
import '../domain/services/provider_registry.dart';

/// Riverpod providers for the media feature's infrastructure layer.
///
/// The domain services themselves are pure Dart — Riverpod is used here
/// only for lifecycle management and dependency injection.

// ── HTTP ─────────────────────────────────────────────────────────────────────

/// Shared [Dio] instance for media feature network calls.
final mediaDioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json'},
  ));
  ref.onDispose(dio.close);
  return dio;
});

// ── AniList ───────────────────────────────────────────────────────────────────

/// [AnilistClient] wired to the shared Dio instance.
final anilistClientProvider = Provider<AnilistClient>((ref) {
  final dio = ref.watch(mediaDioProvider);
  return AnilistClient(DioAnilistExecutor(dio));
});

/// [AnilistProvider] — the single AniList implementation used in this app.
final anilistProviderInstanceProvider = Provider<AnilistProvider>((ref) {
  return AnilistProvider(ref.watch(anilistClientProvider));
});

// ── Registry ──────────────────────────────────────────────────────────────────

/// Singleton [ProviderRegistry] for the application lifetime.
///
/// All concrete providers are registered here.
final providerRegistryProvider = Provider<ProviderRegistry>((ref) {
  final registry = ProviderRegistry();
  final anilist = ref.watch(anilistProviderInstanceProvider);
  registry.registerMetadataProvider(anilist);
  registry.registerRecommendationProvider(anilist);
  registry.registerEpisodeMetadataProvider(anilist);
  return registry;
});

// ── Orchestrator ──────────────────────────────────────────────────────────────

/// [MetadataSearchOrchestrator] wired to the registry.
///
/// Provider preference defaults to null (all eligible providers queried
/// in registration order).
final metadataSearchOrchestratorProvider =
    Provider<MetadataSearchOrchestrator>(
  (ref) => MetadataSearchOrchestrator(
    registry: ref.watch(providerRegistryProvider),
  ),
);

// ── Repositories ──────────────────────────────────────────────────────────────

/// [MetadataRepository] backed by the provider registry and the Drift cache.
///
/// Override [appDatabaseProvider] in tests to inject an in-memory database.
final metadataRepositoryProvider = Provider<MetadataRepository>((ref) {
  return DriftMetadataRepository(
    registry: ref.watch(providerRegistryProvider),
    mediaDao: ref.watch(mediaDaoProvider),
    seasonDao: ref.watch(seasonDaoProvider),
    metadataCacheDao: ref.watch(metadataCacheDaoProvider),
  );
});

/// [RecommendationRepository] backed by the provider registry.
final recommendationRepositoryProvider = Provider<RecommendationRepository>((ref) {
  return DriftRecommendationRepository(
    registry: ref.watch(providerRegistryProvider),
  );
});