import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:flurre/app/app.dart';
import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/di/media_providers.dart';
import 'package:flurre/features/media/domain/artwork.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flurre/features/media/domain/models/continue_watching_entry.dart';
import 'package:flurre/features/media/domain/episode.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flurre/features/media/domain/providers/metadata_provider.dart';
import 'package:flurre/features/media/domain/providers/provider_identity.dart';
import 'package:flurre/features/media/domain/rating_info.dart';
import 'package:flurre/features/media/domain/services/metadata_search_orchestrator.dart';
import 'package:flurre/features/media/domain/services/provider_registry.dart';
import 'package:flurre/features/search/presentation/search_notifier.dart';
import 'package:flurre/features/search/presentation/search_result_card.dart';
import 'package:flurre/features/search/presentation/search_screen.dart';
import 'package:flurre/features/search/presentation/search_state.dart';
import 'package:flurre/features/media/domain/provider_id.dart';
import 'package:flurre/features/media/domain/repositories/home_repository.dart';
import 'package:flurre/features/home/di/home_providers.dart';
import 'package:flurre/features/media/domain/repositories/metadata_repository.dart';
import 'package:flurre/features/media/domain/value_objects/provider_preference.dart';
import 'package:flurre/features/media/domain/value_objects/search_result.dart';
import 'package:flurre/features/media/domain/services/metadata_resolver.dart';

// ── Fakes ─────────────────────────────────────────────────────────────────────

/// A fake metadata provider that returns canned results or throws.
class _FakeMetadataProvider implements MetadataProvider {
  _FakeMetadataProvider({
    this.searchResults = const [],
    this.shouldFail = false,
    this.errorMessage = 'Simulated failure',
  });

  @override
  final ProviderIdentity identity = const ProviderIdentity(
    providerId: 'fake',
    displayName: 'Fake Provider',
    capabilities: {ProviderCapability.search, ProviderCapability.metadata},
  );

  final List<Media> searchResults;
  final bool shouldFail;
  final String errorMessage;
  int searchCallCount = 0;
  String? lastQuery;

  @override
  Future<List<Media>> search(String query) async {
    searchCallCount++;
    lastQuery = query;
    if (shouldFail) throw NetworkError(errorMessage);
    return searchResults;
  }

  @override
  Future<Media?> getMedia(String providerMediaId) async => null;
}

// ── Test helpers ──────────────────────────────────────────────────────────────

/// Creates a minimal [Media] domain object for testing.
Media _media({
  String id = 'test:1',
  String title = 'Test Anime',
  List<String> alternateTitles = const [],
  int? releaseYear,
  MediaStatus? status,
  RatingInfo? rating,
  int? totalEpisodeCount,
  List<Artwork> artworks = const [],
  List<ProviderId> providerIds = const [],
}) {
  return Media(
    id: id,
    title: title,
    alternateTitles: alternateTitles,
    releaseYear: releaseYear,
    status: status,
    rating: rating,
    totalEpisodeCount: totalEpisodeCount,
    artworks: artworks,
    providerIds: providerIds,
  );
}

/// Builds a [ProviderScope] with a [SearchScreen] and optional overrides.
///
/// Uses a minimal GoRouter to allow navigation testing.
Widget _buildApp({List<Override> overrides = const []}) {
  final router = GoRouter(
    initialLocation: '/search',
    routes: [GoRoute(path: '/search', builder: (_, _) => const SearchScreen())],
  );

  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(routerConfig: router),
  );
}

class _FakeMetadataRepository implements MetadataRepository {
  _FakeMetadataRepository(this.orchestrator);
  final MetadataSearchOrchestrator orchestrator;

  @override
  Future<AggregatedSearchResult> search(
    String query, {
    ProviderPreference? preference,
  }) {
    return orchestrator.search(query);
  }

  @override
  Future<Media?> getMedia(
    String providerId,
    String providerMediaId, {
    bool allowRefresh = true,
  }) async => null;

  @override
  Future<List<Episode>> getEpisodes(
    String providerId,
    String providerMediaId,
  ) async => [];

  @override
  Future<List<Episode>> getEpisodesForSeason(
    String providerId,
    String seasonId,
  ) async => [];

  @override
  Future<Episode?> getEpisodeById(String providerId, String episodeId) async =>
      null;

  @override
  Future<List<ResolvedMedia>> resolve(AggregatedSearchResult result) async {
    return result.allMedia
        .map((m) => ResolvedMedia(media: m, provenance: {}))
        .toList();
  }

  @override
  Future<void> invalidateCache(
    String providerId,
    String providerMediaId,
  ) async {}
}

/// Creates overrides that wire a [_FakeMetadataProvider] into the
/// search orchestrator via the real DI chain.
List<Override> _overridesWithProvider(_FakeMetadataProvider fakeProvider) {
  final registry = ProviderRegistry();
  registry.registerMetadataProvider(fakeProvider);
  final orchestrator = MetadataSearchOrchestrator(registry: registry);
  final repository = _FakeMetadataRepository(orchestrator);

  return [
    providerRegistryProvider.overrideWithValue(registry),
    metadataSearchOrchestratorProvider.overrideWithValue(orchestrator),
    metadataRepositoryProvider.overrideWithValue(repository),
  ];
}

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  // ── 1. Screen renders ───────────────────────────────────────────────────

  group('Search screen rendering', () {
    testWidgets('renders search field and initial prompt', (tester) async {
      final overrides = _overridesWithProvider(_FakeMetadataProvider());

      await tester.pumpWidget(_buildApp(overrides: overrides));
      await tester.pumpAndSettle();

      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Search anime across providers'), findsOneWidget);
    });
  });

  // ── 2. Empty query does not search ──────────────────────────────────────

  group('Empty query handling', () {
    testWidgets('submitting empty query does not trigger search', (
      tester,
    ) async {
      final fakeProvider = _FakeMetadataProvider();
      final overrides = _overridesWithProvider(fakeProvider);

      await tester.pumpWidget(_buildApp(overrides: overrides));
      await tester.pumpAndSettle();

      // Submit empty text.
      await tester.enterText(find.byType(TextField), '');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(fakeProvider.searchCallCount, 0);
      expect(find.text('Search anime across providers'), findsOneWidget);
    });

    testWidgets('submitting whitespace-only query does not trigger search', (
      tester,
    ) async {
      final fakeProvider = _FakeMetadataProvider();
      final overrides = _overridesWithProvider(fakeProvider);

      await tester.pumpWidget(_buildApp(overrides: overrides));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '   ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(fakeProvider.searchCallCount, 0);
    });
  });

  // ── 3. Search submission triggers orchestrator ──────────────────────────

  group('Search submission', () {
    testWidgets('entering text and submitting triggers orchestrator', (
      tester,
    ) async {
      final fakeProvider = _FakeMetadataProvider(
        searchResults: [_media(title: 'Naruto')],
      );
      final overrides = _overridesWithProvider(fakeProvider);

      await tester.pumpWidget(_buildApp(overrides: overrides));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'naruto');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(fakeProvider.searchCallCount, 1);
      expect(fakeProvider.lastQuery, 'naruto');
    });
  });

  // ── 4. Loading state ────────────────────────────────────────────────────

  group('Loading state', () {
    testWidgets('shows loading indicator during search', (tester) async {
      // Use a provider that delays indefinitely.
      final registry = ProviderRegistry();
      registry.registerMetadataProvider(_SlowFakeProvider());
      final orchestrator = MetadataSearchOrchestrator(registry: registry);
      final repository = _FakeMetadataRepository(orchestrator);
      final overrides = [
        providerRegistryProvider.overrideWithValue(registry),
        metadataSearchOrchestratorProvider.overrideWithValue(orchestrator),
        metadataRepositoryProvider.overrideWithValue(repository),
      ];

      await tester.pumpWidget(_buildApp(overrides: overrides));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'test');
      await tester.testTextInput.receiveAction(TextInputAction.search);

      // Pump once to trigger the state change but not complete the future.
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  // ── 5. Single result renders ────────────────────────────────────────────

  group('Results rendering', () {
    testWidgets('single result displays title, year, status, rating', (
      tester,
    ) async {
      final fakeProvider = _FakeMetadataProvider(
        searchResults: [
          _media(
            id: 'test:1',
            title: 'Attack on Titan',
            alternateTitles: ['Shingeki no Kyojin'],
            releaseYear: 2013,
            status: MediaStatus.completed,
            rating: const RatingInfo(value: 84, scale: 100, source: 'anilist'),
            totalEpisodeCount: 75,
          ),
        ],
      );
      final overrides = _overridesWithProvider(fakeProvider);

      await tester.pumpWidget(_buildApp(overrides: overrides));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'attack');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.byType(SearchResultCard), findsOneWidget);
      expect(find.text('Attack on Titan'), findsOneWidget);
      expect(find.text('Shingeki no Kyojin'), findsOneWidget);
      expect(find.text('2013'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('★ 8.4'), findsOneWidget);
      expect(find.text('75 eps'), findsOneWidget);
    });

    // ── 6. Multiple results render ────────────────────────────────────────

    testWidgets('multiple results render as separate cards', (tester) async {
      final fakeProvider = _FakeMetadataProvider(
        searchResults: [
          _media(id: 'test:1', title: 'Alpha Series'),
          _media(id: 'test:2', title: 'Beta Series'),
          _media(id: 'test:3', title: 'Gamma Series'),
        ],
      );
      final overrides = _overridesWithProvider(fakeProvider);

      await tester.pumpWidget(_buildApp(overrides: overrides));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'series');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.byType(SearchResultCard), findsNWidgets(3));
      expect(find.text('Alpha Series'), findsOneWidget);
      expect(find.text('Beta Series'), findsOneWidget);
      expect(find.text('Gamma Series'), findsOneWidget);
    });
  });

  // ── 7. Empty results state ──────────────────────────────────────────────

  group('Empty results', () {
    testWidgets('shows no-results message when search returns empty', (
      tester,
    ) async {
      final fakeProvider = _FakeMetadataProvider(searchResults: []);
      final overrides = _overridesWithProvider(fakeProvider);

      await tester.pumpWidget(_buildApp(overrides: overrides));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'xyznonexistent');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.textContaining('No results found'), findsOneWidget);
      expect(find.byType(SearchResultCard), findsNothing);
    });
  });

  // ── 8. Error state ──────────────────────────────────────────────────────

  group('Error state', () {
    testWidgets(
      'shows error message and retry button when all providers fail',
      (tester) async {
        final fakeProvider = _FakeMetadataProvider(
          shouldFail: true,
          errorMessage: 'Network connection lost',
        );
        final overrides = _overridesWithProvider(fakeProvider);

        await tester.pumpWidget(_buildApp(overrides: overrides));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'test');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();

        expect(find.text('Network connection lost'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      },
    );
  });

  // ── 9. Retry ────────────────────────────────────────────────────────────

  group('Retry behavior', () {
    testWidgets('tapping retry re-triggers the search', (tester) async {
      // Start with a failing provider, then make it succeed on retry.
      var callCount = 0;
      final registry = ProviderRegistry();
      registry.registerMetadataProvider(
        _CountingFakeProvider(
          onSearch: (query) {
            callCount++;
            if (callCount == 1) {
              throw const NetworkError('First attempt fails');
            }
            return [_media(title: 'Recovered Result')];
          },
        ),
      );
      final orchestrator = MetadataSearchOrchestrator(registry: registry);
      final repository = _FakeMetadataRepository(orchestrator);

      await tester.pumpWidget(
        _buildApp(
          overrides: [
            providerRegistryProvider.overrideWithValue(registry),
            metadataSearchOrchestratorProvider.overrideWithValue(orchestrator),
            metadataRepositoryProvider.overrideWithValue(repository),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // First search fails.
      await tester.enterText(find.byType(TextField), 'test');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);
      expect(callCount, 1);

      // Tap retry.
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(callCount, 2);
      expect(find.text('Recovered Result'), findsOneWidget);
    });
  });

  // ── 10. Result tap behavior ─────────────────────────────────────────────

  group('Result tap', () {
    testWidgets('tapping a result navigates to detail screen', (tester) async {
      final fakeProvider = _FakeMetadataProvider(
        searchResults: [
          _media(
            id: 'fake:123',
            title: 'Tapped Anime',
            providerIds: const [ProviderId(provider: 'fake', id: '123')],
          ),
        ],
      );
      final overrides = _overridesWithProvider(fakeProvider);

      String? pushedLocation;
      final router = GoRouter(
        initialLocation: '/search',
        routes: [
          GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
          GoRoute(
            path: '/media/:providerId/:providerMediaId',
            builder: (context, state) {
              pushedLocation = state.uri.toString();
              return const Scaffold(body: Text('Detail Screen'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'tap test');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(SearchResultCard));
      await tester.pumpAndSettle();

      expect(pushedLocation, '/media/fake/123');
      expect(find.text('Detail Screen'), findsOneWidget);
    });
  });

  // ── 11. Provider-specific data not exposed ──────────────────────────────

  group('Provider abstraction', () {
    testWidgets('no provider ID or AniList branding appears in UI', (
      tester,
    ) async {
      final fakeProvider = _FakeMetadataProvider(
        searchResults: [_media(id: 'anilist:12345', title: 'Some Anime')],
      );
      final overrides = _overridesWithProvider(fakeProvider);

      await tester.pumpWidget(_buildApp(overrides: overrides));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'some');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // The provider ID ('anilist', 'fake', etc.) must not appear in the UI.
      expect(find.text('anilist'), findsNothing);
      expect(find.text('AniList'), findsNothing);
      expect(find.text('Fake Provider'), findsNothing);
      expect(find.text('fake'), findsNothing);

      // The internal ID should not leak.
      expect(find.text('anilist:12345'), findsNothing);

      // The normalized title should be visible.
      expect(find.text('Some Anime'), findsOneWidget);
    });
  });

  // ── 12. Navigation still works ──────────────────────────────────────────

  group('Navigation integration', () {
    testWidgets('navigation bar renders and search tab is functional', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final fakeProvider = _FakeMetadataProvider(
        searchResults: [_media(title: 'Tapped Anime')],
      );
      final overrides = _overridesWithProvider(fakeProvider);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...overrides,
            homeRepositoryProvider.overrideWithValue(_FakeHomeRepository()),
          ],
          child: const FlurreApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Confirm navigation bar is present.
      expect(find.byType(NavigationBar), findsOneWidget);

      // Tap Search destination.
      await tester.tap(find.text('Search').first);
      await tester.pumpAndSettle();

      // The search screen should render.
      expect(find.byType(TextField), findsOneWidget);

      // Can navigate away and back.
      await tester.tap(find.text('Home').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Search').first);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  // ── 13. SearchNotifier unit tests ───────────────────────────────────────

  group('SearchNotifier', () {
    test('initial state is SearchInitial', () {
      final container = ProviderContainer(
        overrides: _overridesWithProvider(_FakeMetadataProvider()),
      );
      addTearDown(container.dispose);

      final state = container.read(searchNotifierProvider);
      expect(state, isA<SearchInitial>());
    });

    test('search with results produces SearchSuccess', () async {
      final container = ProviderContainer(
        overrides: _overridesWithProvider(
          _FakeMetadataProvider(searchResults: [_media(title: 'Result')]),
        ),
      );
      addTearDown(container.dispose);

      await container.read(searchNotifierProvider.notifier).search('test');

      final state = container.read(searchNotifierProvider);
      expect(state, isA<SearchSuccess>());
      expect((state as SearchSuccess).results, hasLength(1));
    });

    test('search with empty results produces SearchEmpty', () async {
      final container = ProviderContainer(
        overrides: _overridesWithProvider(_FakeMetadataProvider()),
      );
      addTearDown(container.dispose);

      await container.read(searchNotifierProvider.notifier).search('nothing');

      final state = container.read(searchNotifierProvider);
      expect(state, isA<SearchEmpty>());
    });

    test('search with all providers failing produces SearchError', () async {
      final container = ProviderContainer(
        overrides: _overridesWithProvider(
          _FakeMetadataProvider(shouldFail: true),
        ),
      );
      addTearDown(container.dispose);

      await container.read(searchNotifierProvider.notifier).search('test');

      final state = container.read(searchNotifierProvider);
      expect(state, isA<SearchError>());
    });

    test('empty query produces SearchInitial without search call', () async {
      final fakeProvider = _FakeMetadataProvider();
      final container = ProviderContainer(
        overrides: _overridesWithProvider(fakeProvider),
      );
      addTearDown(container.dispose);

      await container.read(searchNotifierProvider.notifier).search('');

      expect(container.read(searchNotifierProvider), isA<SearchInitial>());
      expect(fakeProvider.searchCallCount, 0);
    });

    test('retry re-executes the last query', () async {
      final fakeProvider = _FakeMetadataProvider(shouldFail: true);
      final container = ProviderContainer(
        overrides: _overridesWithProvider(fakeProvider),
      );
      addTearDown(container.dispose);

      await container.read(searchNotifierProvider.notifier).search('retrytest');
      expect(fakeProvider.searchCallCount, 1);

      await container.read(searchNotifierProvider.notifier).retry();
      expect(fakeProvider.searchCallCount, 2);
      expect(fakeProvider.lastQuery, 'retrytest');
    });
  });
}

// ── Supporting fake providers ─────────────────────────────────────────────────

/// A provider that never completes — used to verify loading state.
class _SlowFakeProvider implements MetadataProvider {
  @override
  final ProviderIdentity identity = const ProviderIdentity(
    providerId: 'slow',
    displayName: 'Slow',
    capabilities: {ProviderCapability.search},
  );

  @override
  Future<List<Media>> search(String query) {
    // Never completes — Completer without complete(). No timer created.
    return Completer<List<Media>>().future;
  }

  @override
  Future<Media?> getMedia(String providerMediaId) async => null;
}

/// A provider whose search behavior is controlled by a callback.
class _CountingFakeProvider implements MetadataProvider {
  _CountingFakeProvider({required this.onSearch});

  final List<Media> Function(String query) onSearch;

  @override
  final ProviderIdentity identity = const ProviderIdentity(
    providerId: 'counting',
    displayName: 'Counting',
    capabilities: {ProviderCapability.search, ProviderCapability.metadata},
  );

  @override
  Future<List<Media>> search(String query) async => onSearch(query);

  @override
  Future<Media?> getMedia(String providerMediaId) async => null;
}

class _FakeHomeRepository implements HomeRepository {
  @override
  Future<List<Media>> getFeatured() async => [];
  @override
  Future<List<ContinueWatchingEntry>> getContinueWatching({
    int limit = 30,
    int offset = 0,
  }) async => [];
  @override
  Future<List<ContinueWatchingEntry>> getHistory({
    int limit = 30,
    int offset = 0,
  }) async => [];
  @override
  Future<List<Media>> getDiscover() async => [];
  @override
  Future<List<Media>> getRecentlyWatched() async => [];
  @override
  Future<List<Media>> getWatchlist() async => [];
}
