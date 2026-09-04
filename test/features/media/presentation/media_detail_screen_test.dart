import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/data/database/app_database.dart';
import 'package:flurre/features/media/data/repositories/drift_metadata_repository.dart';
import 'package:flurre/features/media/di/media_providers.dart';
import 'package:flurre/features/media/domain/artwork.dart';
import 'package:flurre/features/media/domain/episode.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flurre/features/media/domain/provider_id.dart';
import 'package:flurre/features/media/domain/providers/episode_metadata_provider.dart';
import 'package:flurre/features/media/domain/providers/metadata_provider.dart';
import 'package:flurre/features/media/domain/providers/provider_identity.dart';
import 'package:flurre/features/media/domain/season.dart';
import 'package:flurre/features/media/domain/services/provider_registry.dart';
import 'package:flurre/features/media/presentation/media_detail_screen.dart';

// ── Fakes ──────────────────────────────────────────────────────────────────

class _FakeProvider implements MetadataProvider, EpisodeMetadataProvider {
  @override
  ProviderIdentity identity = const ProviderIdentity(
    providerId: 'fake',
    displayName: 'Fake Provider',
    capabilities: {ProviderCapability.metadata, ProviderCapability.episodes},
  );

  Media? mediaToReturn;
  Object? errorToThrow;
  List<Episode> episodesToReturn = [];
  int getMediaCallCount = 0;
  Completer<Media?>? completer;

  @override
  Future<Media?> getMedia(String providerMediaId) async {
    getMediaCallCount++;
    if (completer != null) return completer!.future;
    if (errorToThrow != null) throw errorToThrow!;
    return mediaToReturn;
  }

  @override
  Future<List<Episode>> getEpisodes(String providerMediaId) async {
    return episodesToReturn;
  }

  @override
  Future<List<Episode>> getEpisodesForSeason(String seasonId) async {
    return episodesToReturn.where((e) => e.seasonId == seasonId).toList();
  }

  @override
  Future<Episode?> getEpisode(String providerMediaId, int episodeNumber) async {
    try {
      return episodesToReturn.firstWhere(
        (e) => e.episodeNumber == episodeNumber,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Episode?> getEpisodeById(String episodeId) async => null;

  @override
  Future<List<Media>> search(String query) async => [];
}

// ── Test Setup ─────────────────────────────────────────────────────────────

Widget _buildApp(ProviderContainer container) {
  final router = GoRouter(
    initialLocation: '/media/fake/1',
    routes: [
      GoRoute(
        path: '/media/:providerId/:providerMediaId',
        builder: (context, state) => MediaDetailScreen(
          providerId: state.pathParameters['providerId']!,
          providerMediaId: state.pathParameters['providerMediaId']!,
        ),
      ),
    ],
  );

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  late AppDatabase db;
  late _FakeProvider fakeProvider;
  late ProviderRegistry registry;
  late DriftMetadataRepository repository;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fakeProvider = _FakeProvider();
    registry = ProviderRegistry()..registerMetadataProvider(fakeProvider);

    repository = DriftMetadataRepository(
      mediaDao: db.mediaDao,
      seasonDao: db.seasonDao,
      metadataCacheDao: db.metadataCacheDao,
      registry: registry,
    );

    container = ProviderContainer(
      overrides: [metadataRepositoryProvider.overrideWithValue(repository)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  final testMedia = Media(
    id: 'fake:1',
    title: 'Test Media',
    description: 'Test Description',
    providerIds: const [ProviderId(provider: 'fake', id: '1')],
    artworks: const [Artwork(source: 'poster.jpg', type: ArtworkType.poster)],
    seasons: const [Season(id: 'fake:s1', mediaId: 'fake:1', seasonNumber: 1)],
  );

  group('Media Detail', () {
    testWidgets('1. Detail route opens', (tester) async {
      fakeProvider.mediaToReturn = testMedia;
      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();
      expect(find.byType(MediaDetailScreen), findsOneWidget);
    });

    testWidgets('2. Loading state', (tester) async {
      fakeProvider.completer = Completer<Media?>();
      await tester.pumpWidget(_buildApp(container));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('3. Cached media displays', (tester) async {
      fakeProvider.mediaToReturn = testMedia;
      // Pre-populate cache
      await repository.getMedia('fake', '1'); // Fetch once
      fakeProvider.getMediaCallCount = 0; // Reset count
      fakeProvider.errorToThrow = const NetworkError('Should not be called');

      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.text('Test Media'), findsOneWidget);
      expect(fakeProvider.getMediaCallCount, 0); // Didn't hit network
    });

    testWidgets('4. Missing cache loads provider data', (tester) async {
      fakeProvider.mediaToReturn = testMedia;
      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.text('Test Media'), findsOneWidget);
      expect(fakeProvider.getMediaCallCount, 1);
    });

    testWidgets('5. Stale cache remains usable', (tester) async {
      fakeProvider.mediaToReturn = testMedia;
      await repository.getMedia('fake', '1');
      fakeProvider.getMediaCallCount = 0;

      fakeProvider.errorToThrow = const NetworkError('Fail');

      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();
      expect(find.text('Test Media'), findsOneWidget);
    });

    testWidgets('6. Provider failure with cached data', (tester) async {
      fakeProvider.mediaToReturn = testMedia;
      await repository.getMedia('fake', '1'); // Cache it

      // Now make provider fail
      fakeProvider.errorToThrow = const NetworkError('Fail');

      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.text('Test Media'), findsOneWidget);
    });

    testWidgets('7. Provider failure without cached data', (tester) async {
      fakeProvider.errorToThrow = const NetworkError('Fail');
      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to load details. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('8. Artwork rendering', (tester) async {
      fakeProvider.mediaToReturn = testMedia;
      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsWidgets);
    });

    testWidgets('9. Metadata rendering', (tester) async {
      fakeProvider.mediaToReturn = Media(
        id: 'fake:1',
        title: 'Test Media',
        description: 'Test Description',
        providerIds: const [ProviderId(provider: 'fake', id: '1')],
        releaseYear: 2021,
        totalEpisodeCount: 12,
        genres: const ['Action', 'Sci-Fi'],
        artworks: const [
          Artwork(source: 'poster.jpg', type: ArtworkType.poster),
        ],
      );
      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.text('2021'), findsOneWidget);
      expect(find.text('12 episodes'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
      expect(find.text('Sci-Fi'), findsOneWidget);
      expect(find.text('Test Description'), findsOneWidget);
    });

    testWidgets('10. Seasons/episodes when present', (tester) async {
      fakeProvider.mediaToReturn = Media(
        id: 'fake:1',
        title: 'Test Media',
        description: 'Test Description',
        providerIds: const [ProviderId(provider: 'fake', id: '1')],
        seasons: const [
          Season(
            id: 's1',
            mediaId: 'fake:1',
            seasonNumber: 1,
            title: 'Season 1',
            episodeCount: 12,
          ),
        ],
      );
      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.text('No episodes available.'), findsOneWidget);
    });
  });
}
