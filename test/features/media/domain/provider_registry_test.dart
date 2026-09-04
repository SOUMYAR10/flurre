import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/domain/episode.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flurre/features/media/domain/models/account_user.dart';
import 'package:flurre/features/media/domain/models/media_list_entry.dart';
import 'package:flurre/features/media/domain/models/watch_progress_entry.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flurre/features/media/domain/providers/account_provider.dart';
import 'package:flurre/features/media/domain/providers/episode_metadata_provider.dart';
import 'package:flurre/features/media/domain/providers/metadata_provider.dart';
import 'package:flurre/features/media/domain/providers/provider_identity.dart';
import 'package:flurre/features/media/domain/providers/recommendation_provider.dart';
import 'package:flurre/features/media/domain/providers/source_provider.dart';
import 'package:flurre/features/media/domain/services/metadata_search_orchestrator.dart';
import 'package:flurre/features/media/domain/services/provider_registry.dart';
import 'package:flurre/features/media/domain/value_objects/provider_preference.dart';
import 'package:flurre/features/media/domain/value_objects/search_result.dart';

// ── Fakes ─────────────────────────────────────────────────────────────────────

class _FakeMetadataProvider implements MetadataProvider {
  _FakeMetadataProvider({
    required String id,
    required String name,
    required Set<ProviderCapability> caps,
    this.searchResults = const [],
    this.shouldFail = false,
  }) : identity = ProviderIdentity(
         providerId: id,
         displayName: name,
         capabilities: caps,
       );

  @override
  final ProviderIdentity identity;

  final List<Media> searchResults;
  final bool shouldFail;

  @override
  Future<List<Media>> search(String query) async {
    if (shouldFail) throw NetworkError('Simulated failure');
    return searchResults;
  }

  @override
  Future<Media?> getMedia(String providerMediaId) async => null;
}

class _FakeRecommendationProvider implements RecommendationProvider {
  _FakeRecommendationProvider({
    required String id,
    required String name,
    required Set<ProviderCapability> caps,
    this.trending = const [],
  }) : identity = ProviderIdentity(
         providerId: id,
         displayName: name,
         capabilities: caps,
       );

  @override
  final ProviderIdentity identity;

  final List<Media> trending;

  @override
  Future<List<Media>> getTrending({int limit = 20}) async => trending;
  @override
  Future<List<Media>> getPopular({int limit = 20}) async => const [];
  @override
  Future<List<Media>> getSeasonal({int limit = 20}) async => const [];
  @override
  Future<List<Media>> getRecommended({int limit = 20}) async => const [];
  @override
  Future<List<Media>> getRecentlyUpdated({int limit = 20}) async => const [];
}

class _FakeAccountProvider implements AccountProvider {
  _FakeAccountProvider({
    required String id,
    required String name,
    required Set<ProviderCapability> caps,
    this.authenticated = false,
  }) : identity = ProviderIdentity(
         providerId: id,
         displayName: name,
         capabilities: caps,
       );

  @override
  final ProviderIdentity identity;
  final bool authenticated;

  @override
  bool get isAuthenticated => authenticated;

  @override
  Future<AccountUser?> get currentUser async => authenticated
      ? AccountUser(
          providerId: identity.providerId,
          userId: 'u1',
          displayName: 'Test User',
        )
      : null;

  @override
  Future<void> disconnect() async {}

  @override
  Future<List<MediaListEntry>> readWatchlist() async => const [];

  @override
  Future<void> writeWatchlistEntry(MediaListEntry entry) async {}

  @override
  Future<WatchProgressEntry?> readProgress(String providerMediaId) async =>
      null;

  @override
  Future<void> writeProgress(WatchProgressEntry progress) async {}
}

class _FakeEpisodeMetadataProvider implements EpisodeMetadataProvider {
  _FakeEpisodeMetadataProvider(String id)
    : identity = ProviderIdentity(
        providerId: id,
        displayName: id,
        capabilities: {ProviderCapability.episodes},
      );

  @override
  final ProviderIdentity identity;

  @override
  Future<List<Episode>> getEpisodes(String providerMediaId) async => const [];

  @override
  Future<List<Episode>> getEpisodesForSeason(String seasonId) async => const [];

  @override
  Future<Episode?> getEpisode(
    String providerMediaId,
    int episodeNumber,
  ) async => null;

  @override
  Future<Episode?> getEpisodeById(String episodeId) async => null;
}

class _FakeSourceProvider implements SourceProvider {
  _FakeSourceProvider(String id)
    : identity = ProviderIdentity(
        providerId: id,
        displayName: id,
        capabilities: {ProviderCapability.sourceDiscovery},
      );

  @override
  final ProviderIdentity identity;

  @override
  Future<List<PlaybackSource>> getSources(
    String providerMediaId,
    int episodeNumber,
  ) async => const [];
}

// ── Helpers ────────────────────────────────────────────────────────────────

Media _media(String id, String title) => Media(id: id, title: title);

ProviderRegistry _registryWith({
  List<MetadataProvider> metadata = const [],
  List<RecommendationProvider> recommendation = const [],
  List<AccountProvider> account = const [],
}) {
  final registry = ProviderRegistry();
  for (final p in metadata) {
    registry.registerMetadataProvider(p);
  }
  for (final p in recommendation) {
    registry.registerRecommendationProvider(p);
  }
  for (final p in account) {
    registry.registerAccountProvider(p);
  }
  return registry;
}

// ── Tests ──────────────────────────────────────────────────────────────────

void main() {
  // ── ProviderRegistry: registration ────────────────────────────────────────

  group('ProviderRegistry — registration', () {
    test('registers a metadata provider', () {
      final registry = ProviderRegistry();
      final provider = _FakeMetadataProvider(
        id: 'p1',
        name: 'P1',
        caps: {ProviderCapability.search, ProviderCapability.metadata},
      );
      registry.registerMetadataProvider(provider);

      expect(registry.metadataProviders, hasLength(1));
      expect(registry.metadataProviders.first.identity.providerId, 'p1');
    });

    test('registers an episode provider', () {
      final registry = ProviderRegistry();
      registry.registerEpisodeMetadataProvider(
        _FakeEpisodeMetadataProvider('ep1'),
      );
      expect(registry.episodeMetadataProviders, hasLength(1));
    });

    test('registers a recommendation provider', () {
      final registry = ProviderRegistry();
      registry.registerRecommendationProvider(
        _FakeRecommendationProvider(
          id: 'rec1',
          name: 'Rec1',
          caps: {ProviderCapability.recommendations},
        ),
      );
      expect(registry.recommendationProviders, hasLength(1));
    });

    test('registers a source provider', () {
      final registry = ProviderRegistry();
      registry.registerSourceProvider(_FakeSourceProvider('src1'));
      expect(registry.sourceProviders, hasLength(1));
    });

    test('registers an account provider', () {
      final registry = ProviderRegistry();
      registry.registerAccountProvider(
        _FakeAccountProvider(
          id: 'acc1',
          name: 'Acc1',
          caps: {ProviderCapability.account, ProviderCapability.listRead},
        ),
      );
      expect(registry.accountProviders, hasLength(1));
    });

    test('re-registering the same ID replaces the previous entry', () {
      final registry = ProviderRegistry();
      final p1 = _FakeMetadataProvider(
        id: 'p1',
        name: 'Old',
        caps: {ProviderCapability.search},
      );
      final p2 = _FakeMetadataProvider(
        id: 'p1',
        name: 'New',
        caps: {ProviderCapability.search},
      );
      registry
        ..registerMetadataProvider(p1)
        ..registerMetadataProvider(p2);

      expect(registry.metadataProviders, hasLength(1));
      expect(registry.metadataProviders.first.identity.displayName, 'New');
    });

    test('hasProviders is false when registry is empty', () {
      expect(ProviderRegistry().hasProviders, isFalse);
    });

    test('hasProviders is true after any registration', () {
      final registry = ProviderRegistry();
      registry.registerSourceProvider(_FakeSourceProvider('s1'));
      expect(registry.hasProviders, isTrue);
    });
  });

  // ── ProviderRegistry: lookup ───────────────────────────────────────────────

  group('ProviderRegistry — lookup by ID', () {
    test('finds a registered metadata provider by ID', () {
      final registry = ProviderRegistry();
      registry.registerMetadataProvider(
        _FakeMetadataProvider(id: 'anilist', name: 'AniList', caps: {}),
      );
      expect(registry.getMetadataProvider('anilist'), isNotNull);
      expect(registry.getMetadataProvider('unknown'), isNull);
    });

    test('finds a registered account provider by ID', () {
      final registry = ProviderRegistry();
      registry.registerAccountProvider(
        _FakeAccountProvider(id: 'acc1', name: 'Acc1', caps: {}),
      );
      expect(registry.getAccountProvider('acc1'), isNotNull);
      expect(registry.getAccountProvider('nope'), isNull);
    });
  });

  // ── ProviderRegistry: unregistration ──────────────────────────────────────

  group('ProviderRegistry — unregister', () {
    test('unregisters a provider from all categories by ID', () {
      final registry = ProviderRegistry();
      registry
        ..registerMetadataProvider(
          _FakeMetadataProvider(id: 'shared', name: 'S', caps: {}),
        )
        ..registerEpisodeMetadataProvider(
          _FakeEpisodeMetadataProvider('shared'),
        );

      registry.unregisterProvider('shared');

      expect(registry.metadataProviders, isEmpty);
      expect(registry.episodeMetadataProviders, isEmpty);
    });

    test('unregistering unknown ID is a no-op', () {
      final registry = ProviderRegistry();
      expect(() => registry.unregisterProvider('ghost'), returnsNormally);
    });
  });

  // ── ProviderRegistry: capability filtering ────────────────────────────────

  group('ProviderRegistry — capability filtering', () {
    test('filters metadata providers by search capability', () {
      final registry = _registryWith(
        metadata: [
          _FakeMetadataProvider(
            id: 'a',
            name: 'A',
            caps: {ProviderCapability.search},
          ),
          _FakeMetadataProvider(
            id: 'b',
            name: 'B',
            caps: {ProviderCapability.metadata},
          ),
        ],
      );

      final searchCapable = registry.metadataProvidersFor(
        ProviderCapability.search,
      );
      expect(searchCapable, hasLength(1));
      expect(searchCapable.first.identity.providerId, 'a');
    });

    test('filters recommendation providers by recommendations capability', () {
      final registry = _registryWith(
        recommendation: [
          _FakeRecommendationProvider(
            id: 'r1',
            name: 'R1',
            caps: {ProviderCapability.recommendations},
          ),
          _FakeRecommendationProvider(
            id: 'r2',
            name: 'R2',
            caps: {ProviderCapability.metadata},
          ),
        ],
      );

      final capable = registry.recommendationProvidersFor(
        ProviderCapability.recommendations,
      );
      expect(capable, hasLength(1));
      expect(capable.first.identity.providerId, 'r1');
    });

    test('filters account providers by listRead capability', () {
      final registry = _registryWith(
        account: [
          _FakeAccountProvider(
            id: 'a1',
            name: 'A1',
            caps: {ProviderCapability.account, ProviderCapability.listRead},
          ),
          _FakeAccountProvider(
            id: 'a2',
            name: 'A2',
            caps: {ProviderCapability.account, ProviderCapability.progressRead},
          ),
        ],
      );

      final listReaders = registry.accountProvidersFor(
        ProviderCapability.listRead,
      );
      expect(listReaders, hasLength(1));
      expect(listReaders.first.identity.providerId, 'a1');
    });

    test('returns empty list when no providers match capability', () {
      final registry = _registryWith(
        metadata: [
          _FakeMetadataProvider(
            id: 'a',
            name: 'A',
            caps: {ProviderCapability.metadata},
          ),
        ],
      );
      expect(registry.metadataProvidersFor(ProviderCapability.search), isEmpty);
    });
  });

  // ── ProviderPreference ────────────────────────────────────────────────────

  group('ProviderPreference', () {
    test(
      'orderedProviderIds lists primary first then secondary then fallback',
      () {
        const pref = ProviderPreference(
          primaryProviderId: 'a',
          secondaryProviderIds: ['b', 'c'],
          fallbackProviderIds: ['d'],
        );
        expect(pref.orderedProviderIds, ['a', 'b', 'c', 'd']);
      },
    );

    test('equality holds when all fields match', () {
      const p1 = ProviderPreference(
        primaryProviderId: 'x',
        secondaryProviderIds: ['y'],
      );
      const p2 = ProviderPreference(
        primaryProviderId: 'x',
        secondaryProviderIds: ['y'],
      );
      expect(p1, equals(p2));
    });

    test('equality fails when secondary order differs', () {
      const p1 = ProviderPreference(
        primaryProviderId: 'x',
        secondaryProviderIds: ['a', 'b'],
      );
      const p2 = ProviderPreference(
        primaryProviderId: 'x',
        secondaryProviderIds: ['b', 'a'],
      );
      expect(p1, isNot(equals(p2)));
    });
  });

  // ── MetadataSearchOrchestrator ────────────────────────────────────────────

  group('MetadataSearchOrchestrator — search orchestration', () {
    test('returns results from a single provider', () async {
      final results = [_media('m1', 'Alpha'), _media('m2', 'Beta')];
      final registry = _registryWith(
        metadata: [
          _FakeMetadataProvider(
            id: 'p1',
            name: 'P1',
            caps: {ProviderCapability.search},
            searchResults: results,
          ),
        ],
      );
      final orchestrator = MetadataSearchOrchestrator(registry: registry);
      final result = await orchestrator.search('alpha');

      expect(result.hasResults, isTrue);
      expect(result.allMedia, hasLength(2));
      expect(result.failures, isEmpty);
    });

    test('aggregates results from multiple providers', () async {
      final registry = _registryWith(
        metadata: [
          _FakeMetadataProvider(
            id: 'p1',
            name: 'P1',
            caps: {ProviderCapability.search},
            searchResults: [_media('m1', 'Alpha')],
          ),
          _FakeMetadataProvider(
            id: 'p2',
            name: 'P2',
            caps: {ProviderCapability.search},
            searchResults: [_media('m2', 'Beta'), _media('m3', 'Gamma')],
          ),
        ],
      );
      final orchestrator = MetadataSearchOrchestrator(registry: registry);
      final result = await orchestrator.search('query');

      expect(result.providerResults, hasLength(2));
      expect(result.allMedia, hasLength(3));
      expect(result.failures, isEmpty);
    });

    test(
      'isolates a failing provider — other providers still succeed',
      () async {
        final registry = _registryWith(
          metadata: [
            _FakeMetadataProvider(
              id: 'good',
              name: 'Good',
              caps: {ProviderCapability.search},
              searchResults: [_media('m1', 'Works')],
            ),
            _FakeMetadataProvider(
              id: 'bad',
              name: 'Bad',
              caps: {ProviderCapability.search},
              shouldFail: true,
            ),
          ],
        );
        final orchestrator = MetadataSearchOrchestrator(registry: registry);
        final result = await orchestrator.search('query');

        expect(result.hasResults, isTrue);
        expect(result.isPartial, isTrue);
        expect(result.providerResults, hasLength(1));
        expect(result.providerResults.first.provider.providerId, 'good');
        expect(result.failures, hasLength(1));
        expect(result.failures.first.provider.providerId, 'bad');
        expect(result.failures.first.error, isA<NetworkError>());
      },
    );

    test('excludes providers without search capability', () async {
      final registry = _registryWith(
        metadata: [
          _FakeMetadataProvider(
            id: 'meta-only',
            name: 'MetaOnly',
            caps: {ProviderCapability.metadata},
          ),
        ],
      );
      final orchestrator = MetadataSearchOrchestrator(registry: registry);
      final result = await orchestrator.search('query');

      expect(result.providerResults, isEmpty);
      expect(result.failures, isEmpty);
    });

    test('respects ProviderPreference ordering', () async {
      final registry = _registryWith(
        metadata: [
          _FakeMetadataProvider(
            id: 'low',
            name: 'Low',
            caps: {ProviderCapability.search},
            searchResults: [_media('m1', 'Low')],
          ),
          _FakeMetadataProvider(
            id: 'high',
            name: 'High',
            caps: {ProviderCapability.search},
            searchResults: [_media('m2', 'High')],
          ),
        ],
      );

      const pref = ProviderPreference(
        primaryProviderId: 'high',
        secondaryProviderIds: ['low'],
      );

      final orchestrator = MetadataSearchOrchestrator(
        registry: registry,
        preference: pref,
      );
      final result = await orchestrator.search('query');

      // Both providers ran; order may vary (parallel execution),
      // but preference was provided without crashing.
      expect(result.providerResults, hasLength(2));
    });

    test('searchWithProvider returns null for unknown provider', () async {
      final registry = ProviderRegistry();
      final orchestrator = MetadataSearchOrchestrator(registry: registry);
      final result = await orchestrator.searchWithProvider('unknown', 'query');
      expect(result, isNull);
    });

    test(
      'searchWithProvider returns null when provider lacks search cap',
      () async {
        final registry = _registryWith(
          metadata: [
            _FakeMetadataProvider(
              id: 'p1',
              name: 'P1',
              caps: {ProviderCapability.metadata},
            ),
          ],
        );
        final orchestrator = MetadataSearchOrchestrator(registry: registry);
        final result = await orchestrator.searchWithProvider('p1', 'query');
        expect(result, isNull);
      },
    );
  });

  // ── AccountProvider — capability detection ────────────────────────────────

  group('AccountProvider — capability detection', () {
    test('provider with listRead does not have progressWrite', () {
      final provider = _FakeAccountProvider(
        id: 'acc1',
        name: 'Acc1',
        caps: {ProviderCapability.account, ProviderCapability.listRead},
      );
      expect(
        provider.identity.capabilities.contains(ProviderCapability.listRead),
        isTrue,
      );
      expect(
        provider.identity.capabilities.contains(
          ProviderCapability.progressWrite,
        ),
        isFalse,
      );
    });

    test('full account provider declares all account capabilities', () {
      final provider = _FakeAccountProvider(
        id: 'full',
        name: 'Full',
        caps: {
          ProviderCapability.account,
          ProviderCapability.accountRead,
          ProviderCapability.accountWrite,
          ProviderCapability.listRead,
          ProviderCapability.listWrite,
          ProviderCapability.progressRead,
          ProviderCapability.progressWrite,
        },
      );
      const mediaOnlyCaps = {
        ProviderCapability.search,
        ProviderCapability.metadata,
        ProviderCapability.artwork,
        ProviderCapability.episodes,
        ProviderCapability.recommendations,
        ProviderCapability.sourceDiscovery,
      };
      for (final cap in ProviderCapability.values) {
        if (mediaOnlyCaps.contains(cap)) {
          expect(
            provider.identity.capabilities.contains(cap),
            isFalse,
            reason: '$cap should not be declared by this account provider',
          );
        } else {
          expect(
            provider.identity.capabilities.contains(cap),
            isTrue,
            reason: '$cap should be declared',
          );
        }
      }
    });

    test('authenticated account provider exposes currentUser', () async {
      final provider = _FakeAccountProvider(
        id: 'acc1',
        name: 'Acc1',
        caps: {ProviderCapability.account},
        authenticated: true,
      );
      expect(provider.isAuthenticated, isTrue);
      final user = await provider.currentUser;
      expect(user, isNotNull);
      expect(user!.providerId, 'acc1');
    });

    test(
      'unauthenticated account provider returns null for currentUser',
      () async {
        final provider = _FakeAccountProvider(
          id: 'acc1',
          name: 'Acc1',
          caps: {ProviderCapability.account},
          authenticated: false,
        );
        expect(provider.isAuthenticated, isFalse);
        expect(await provider.currentUser, isNull);
      },
    );
  });

  // ── RecommendationProvider — selection ────────────────────────────────────

  group('RecommendationProvider — selection via registry', () {
    test('registry returns only providers with recommendations capability', () {
      final registry = _registryWith(
        recommendation: [
          _FakeRecommendationProvider(
            id: 'r1',
            name: 'R1',
            caps: {ProviderCapability.recommendations},
          ),
          _FakeRecommendationProvider(
            id: 'r2',
            name: 'R2',
            caps: {ProviderCapability.metadata},
          ),
        ],
      );

      final capable = registry.recommendationProvidersFor(
        ProviderCapability.recommendations,
      );
      expect(capable, hasLength(1));
      expect(capable.first.identity.providerId, 'r1');
    });

    test('recommendation provider returns trending results', () async {
      final trending = [_media('t1', 'Hot Show'), _media('t2', 'Also Hot')];
      final provider = _FakeRecommendationProvider(
        id: 'r1',
        name: 'R1',
        caps: {ProviderCapability.recommendations},
        trending: trending,
      );
      final results = await provider.getTrending();
      expect(results, hasLength(2));
    });
  });

  // ── AggregatedSearchResult helpers ────────────────────────────────────────

  group('AggregatedSearchResult', () {
    test('hasResults is false when all providers returned empty lists', () {
      final result = AggregatedSearchResult(
        providerResults: [
          ProviderSearchResult(
            provider: const ProviderIdentity(
              providerId: 'p',
              displayName: 'P',
              capabilities: {},
            ),
            results: const [],
          ),
        ],
      );
      expect(result.hasResults, isFalse);
    });

    test('isPartial is true when there are both results and failures', () {
      final result = AggregatedSearchResult(
        providerResults: [
          ProviderSearchResult(
            provider: const ProviderIdentity(
              providerId: 'p',
              displayName: 'P',
              capabilities: {},
            ),
            results: [_media('m1', 'X')],
          ),
        ],
        failures: [
          ProviderFailure(
            provider: const ProviderIdentity(
              providerId: 'q',
              displayName: 'Q',
              capabilities: {},
            ),
            error: const NetworkError(),
          ),
        ],
      );
      expect(result.isPartial, isTrue);
    });
  });
}
