import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/auth/oauth_client.dart';
import '../../../core/storage/secure_storage.dart';

import '../../../data/di/database_providers.dart';
import '../data/providers/anilist/anilist_client.dart';
import '../data/providers/anilist/anilist_provider.dart';
import '../data/providers/mal/mal_client.dart';
import '../data/providers/mal/mal_auth_client.dart';
import '../data/providers/mal/mal_provider.dart';
import '../data/providers/tenrai/tenrai_client.dart';
import '../data/providers/tenrai/tenrai_provider.dart';
import '../data/repositories/drift_metadata_repository.dart';
import '../data/repositories/drift_recommendation_repository.dart';
import '../data/services/default_account_sync_service.dart';
import '../domain/repositories/metadata_repository.dart';
import '../domain/repositories/recommendation_repository.dart';
import '../domain/services/account_sync_service.dart';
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

// ── Secure Storage & OAuth ────────────────────────────────────────────────────

final secureStorageProvider = Provider<SecureStorage>((ref) {
  return FlutterSecureStorageImpl(const FlutterSecureStorage());
});

final oauthClientProvider = Provider<OAuthClient>((ref) {
  return FlutterWebAuthClient();
});

// ── MAL ───────────────────────────────────────────────────────────────────────

final malClientIdProvider = Provider<String>((ref) {
  return const String.fromEnvironment('MAL_CLIENT_ID', defaultValue: '');
});

final malAuthClientProvider = FutureProvider<MalAuthClient>((ref) async {
  final dio = ref.watch(mediaDioProvider);
  final clientId = ref.watch(malClientIdProvider);
  final oauthClient = ref.watch(oauthClientProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  
  final authClient = MalAuthClient(
    clientId: clientId,
    oauthClient: oauthClient,
    secureStorage: secureStorage,
    dio: dio,
  );
  await authClient.init();
  return authClient;
});

final malClientProvider = Provider<MalClient>((ref) {
  final dio = ref.watch(mediaDioProvider);
  final clientId = ref.watch(malClientIdProvider);
  final authClient = ref.watch(malAuthClientProvider).valueOrNull; // May be null briefly
  return MalClient(DioMalExecutor(dio, clientId, authClient), auth: authClient);
});

final malProviderInstanceProvider = Provider<MalProvider>((ref) {
  return MalProvider(ref.watch(malClientProvider));
});

// ── Tenrai ────────────────────────────────────────────────────────────────────

final tenraiClientProvider = Provider<TenraiClient>((ref) {
  final dio = ref.watch(mediaDioProvider);
  return TenraiClient(DioTenraiExecutor(dio));
});

final tenraiProviderInstanceProvider = Provider<TenraiProvider>((ref) {
  return TenraiProvider(ref.watch(tenraiClientProvider));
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

  final mal = ref.watch(malProviderInstanceProvider);
  registry.registerMetadataProvider(mal);
  registry.registerRecommendationProvider(mal);
  registry.registerAccountProvider(mal);
  
  final tenrai = ref.watch(tenraiProviderInstanceProvider);
  registry.registerMetadataProvider(tenrai);
  registry.registerRecommendationProvider(tenrai);
  registry.registerEpisodeMetadataProvider(tenrai);
  
  return registry;
});

// ── Services ──────────────────────────────────────────────────────────────────

final accountSyncServiceProvider = Provider<AccountSyncService>((ref) {
  return DefaultAccountSyncService(
    registry: ref.watch(providerRegistryProvider),
  );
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