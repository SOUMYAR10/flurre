import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/features/media/domain/artwork.dart';
import 'package:flurre/features/media/domain/providers/provider_identity.dart';
import 'package:flurre/features/media/domain/rating_info.dart';
import 'package:flurre/features/media/domain/episode.dart';
import 'package:flurre/features/media/domain/library_item.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flurre/features/media/domain/media_provenance.dart';
import 'package:flurre/features/media/domain/media_source.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flurre/features/media/domain/provider_id.dart';
import 'package:flurre/features/media/domain/recommendation.dart';
import 'package:flurre/features/media/domain/search_result.dart';
import 'package:flurre/features/media/domain/season.dart';
import 'package:flurre/features/media/domain/watch_progress.dart';

/// Minimal stub for testing the [ProviderIdentity] contract.
final class _StubIdentityProvider implements ProviderIdentity {
  const _StubIdentityProvider();

  @override
  String get providerId => 'stub';

  @override
  String get displayName => 'Stub Provider';

  @override
  Set<ProviderCapability> get capabilities => const {
        ProviderCapability.search,
        ProviderCapability.metadata,
      };
}

void main() {
  // ── ProviderId ────────────────────────────────────────────────────────────

  group('ProviderId', () {
    test('equality is based on provider and id, ignoring url', () {
      const a = ProviderId(provider: 'anilist', id: '123');
      const b = ProviderId(
        provider: 'anilist',
        id: '123',
        url: 'https://anilist.co/anime/123',
      );
      expect(a, equals(b));
    });

    test('different providers are not equal', () {
      const a = ProviderId(provider: 'anilist', id: '123');
      const b = ProviderId(provider: 'mal', id: '123');
      expect(a, isNot(equals(b)));
    });

    test('different ids are not equal', () {
      const a = ProviderId(provider: 'anilist', id: '123');
      const b = ProviderId(provider: 'anilist', id: '456');
      expect(a, isNot(equals(b)));
    });

    test('hashCode is consistent with equality', () {
      const a = ProviderId(provider: 'anilist', id: '123');
      const b = ProviderId(provider: 'anilist', id: '123');
      expect(a.hashCode, equals(b.hashCode));
    });

    test('toString includes provider and id', () {
      const p = ProviderId(provider: 'mal', id: '42');
      expect(p.toString(), contains('mal'));
      expect(p.toString(), contains('42'));
    });
  });

  // ── Artwork ───────────────────────────────────────────────────────────────

  group('Artwork', () {
    test('constructs with required fields', () {
      const art = Artwork(
        type: ArtworkType.poster,
        source: 'https://example.com/poster.jpg',
      );
      expect(art.type, ArtworkType.poster);
      expect(art.source, 'https://example.com/poster.jpg');
      expect(art.width, isNull);
      expect(art.providerHint, isNull);
    });

    test('all ArtworkType values are distinct', () {
      final types = ArtworkType.values.toSet();
      expect(types.length, equals(ArtworkType.values.length));
    });

    test('can represent all artwork types', () {
      for (final type in ArtworkType.values) {
        final art = Artwork(type: type, source: 'https://example.com/img.jpg');
        expect(art.type, type);
      }
    });
  });

  // ── ProviderCapability ────────────────────────────────────────────────────

  group('ProviderCapability', () {
    test('contains all expected capabilities', () {
      expect(
        ProviderCapability.values,
        containsAll([
          ProviderCapability.search,
          ProviderCapability.metadata,
          ProviderCapability.artwork,
          ProviderCapability.episodes,
          ProviderCapability.recommendations,
          ProviderCapability.sourceDiscovery,
        ]),
      );
    });

    test('can be stored in a Set for capability checks', () {
      const caps = {
        ProviderCapability.search,
        ProviderCapability.metadata,
      };
      expect(caps.contains(ProviderCapability.search), isTrue);
      expect(caps.contains(ProviderCapability.episodes), isFalse);
    });
  });

  // ── MediaProvenance ───────────────────────────────────────────────────────

  group('MediaProvenance', () {
    test('all fields are optional and default to null', () {
      const prov = MediaProvenance();
      expect(prov.titleSource, isNull);
      expect(prov.artworkSource, isNull);
      expect(prov.descriptionSource, isNull);
      expect(prov.ratingSource, isNull);
      expect(prov.episodeMetadataSource, isNull);
    });

    test('can record individual field sources', () {
      const prov = MediaProvenance(
        titleSource: 'anilist',
        artworkSource: 'tmdb',
      );
      expect(prov.titleSource, 'anilist');
      expect(prov.artworkSource, 'tmdb');
      expect(prov.ratingSource, isNull);
    });
  });

  // ── Media ─────────────────────────────────────────────────────────────────

  group('Media', () {
    test('constructs with only required fields', () {
      const media = Media(id: 'flurre_1', title: 'Test Series');
      expect(media.id, 'flurre_1');
      expect(media.title, 'Test Series');
      expect(media.alternateTitles, isEmpty);
      expect(media.artworks, isEmpty);
      expect(media.genres, isEmpty);
      expect(media.seasons, isEmpty);
      expect(media.providerIds, isEmpty);
      expect(media.description, isNull);
      expect(media.releaseYear, isNull);
      expect(media.status, isNull);
      expect(media.rating, isNull);
      expect(media.provenance, isNull);
    });

    test('supports multiple provider IDs from different providers', () {
      const media = Media(
        id: 'flurre_1',
        title: 'Test Series',
        providerIds: [
          ProviderId(provider: 'anilist', id: 'a1'),
          ProviderId(provider: 'mal', id: 'm1'),
          ProviderId(provider: 'tmdb', id: 't1'),
        ],
      );
      expect(media.providerIds.length, 3);
      expect(
        media.providerIds.map((p) => p.provider),
        containsAll(['anilist', 'mal', 'tmdb']),
      );
    });

    test('supports alternate titles', () {
      const media = Media(
        id: 'flurre_2',
        title: 'Canonical Title',
        alternateTitles: ['Native Title', 'Romanized Title'],
      );
      expect(media.alternateTitles.length, 2);
    });

    test('MediaStatus covers expected states', () {
      expect(
        MediaStatus.values,
        containsAll([
          MediaStatus.ongoing,
          MediaStatus.completed,
          MediaStatus.hiatus,
          MediaStatus.cancelled,
          MediaStatus.upcoming,
          MediaStatus.unknown,
        ]),
      );
    });
  });

  // ── Season ────────────────────────────────────────────────────────────────

  group('Season', () {
    test('constructs with required fields', () {
      const season = Season(id: 's1', mediaId: 'm1', seasonNumber: 1);
      expect(season.id, 's1');
      expect(season.mediaId, 'm1');
      expect(season.seasonNumber, 1);
      expect(season.title, isNull);
      expect(season.episodeCount, isNull);
      expect(season.providerIds, isEmpty);
    });

    test('relates to parent media via mediaId', () {
      const season = Season(id: 's2', mediaId: 'flurre_5', seasonNumber: 2);
      expect(season.mediaId, 'flurre_5');
    });
  });

  // ── Episode ───────────────────────────────────────────────────────────────

  group('Episode', () {
    test('constructs without playback URL (no such field exists)', () {
      const episode = Episode(
        id: 'ep1',
        mediaId: 'm1',
        episodeNumber: 1,
      );
      expect(episode.id, 'ep1');
      expect(episode.episodeNumber, 1);
      // Confirm no playback URL — Episode carries only metadata.
    });

    test('season association is optional', () {
      const withSeason = Episode(
        id: 'ep1',
        mediaId: 'm1',
        episodeNumber: 1,
        seasonId: 's1',
      );
      const withoutSeason = Episode(
        id: 'ep2',
        mediaId: 'm1',
        episodeNumber: 2,
      );
      expect(withSeason.seasonId, 's1');
      expect(withoutSeason.seasonId, isNull);
    });

    test('optional metadata fields default to null', () {
      const episode = Episode(id: 'ep3', mediaId: 'm1', episodeNumber: 3);
      expect(episode.title, isNull);
      expect(episode.description, isNull);
      expect(episode.thumbnail, isNull);
      expect(episode.durationSeconds, isNull);
      expect(episode.airDate, isNull);
    });
  });

  // ── WatchProgress ─────────────────────────────────────────────────────────

  group('WatchProgress', () {
    final inProgress = WatchProgress(
      mediaId: 'm1',
      episodeId: 'ep1',
      positionSeconds: 600,
      durationSeconds: 1200,
      completionState: WatchCompletionState.inProgress,
      lastWatchedAt: DateTime(2024, 6, 1),
    );

    test('progressFraction returns correct ratio', () {
      expect(inProgress.progressFraction, closeTo(0.5, 0.001));
    });

    test('progressFraction is null when duration is unknown', () {
      final p = WatchProgress(
        mediaId: 'm1',
        episodeId: 'ep1',
        positionSeconds: 300,
        completionState: WatchCompletionState.inProgress,
        lastWatchedAt: DateTime(2024),
      );
      expect(p.progressFraction, isNull);
    });

    test('progressFraction is null when duration is zero', () {
      final p = WatchProgress(
        mediaId: 'm1',
        episodeId: 'ep1',
        positionSeconds: 0,
        durationSeconds: 0,
        completionState: WatchCompletionState.notStarted,
        lastWatchedAt: DateTime(2024),
      );
      expect(p.progressFraction, isNull);
    });

    test('canResume is true when inProgress with positive position', () {
      expect(inProgress.canResume, isTrue);
    });

    test('canResume is false when completed', () {
      final completed = WatchProgress(
        mediaId: 'm1',
        episodeId: 'ep1',
        positionSeconds: 1200,
        durationSeconds: 1200,
        completionState: WatchCompletionState.completed,
        lastWatchedAt: DateTime(2024),
      );
      expect(completed.canResume, isFalse);
      expect(completed.isCompleted, isTrue);
    });

    test('canResume is false when not started', () {
      final notStarted = WatchProgress(
        mediaId: 'm1',
        episodeId: 'ep1',
        positionSeconds: 0,
        completionState: WatchCompletionState.notStarted,
        lastWatchedAt: DateTime(2024),
      );
      expect(notStarted.canResume, isFalse);
      expect(notStarted.isCompleted, isFalse);
    });

    test('canResume is false when inProgress but position is 0', () {
      final atStart = WatchProgress(
        mediaId: 'm1',
        episodeId: 'ep1',
        positionSeconds: 0,
        completionState: WatchCompletionState.inProgress,
        lastWatchedAt: DateTime(2024),
      );
      expect(atStart.canResume, isFalse);
    });
  });

  // ── LibraryItem ───────────────────────────────────────────────────────────

  group('LibraryItem', () {
    test('defaults to not in watchlist and not favorite', () {
      final item = LibraryItem(mediaId: 'm1', addedAt: DateTime(2024));
      expect(item.isInWatchlist, isFalse);
      expect(item.isFavorite, isFalse);
    });

    test('holds only mediaId, not the full Media object', () {
      final item = LibraryItem(
        mediaId: 'flurre_42',
        addedAt: DateTime(2024),
        isInWatchlist: true,
      );
      expect(item.mediaId, 'flurre_42');
      expect(item.isInWatchlist, isTrue);
    });
  });

  // ── MediaSource ───────────────────────────────────────────────────────────

  group('MediaSource', () {
    test('constructs without playback URL (no such field)', () {
      const source = MediaSource(
        providerId: 'provider_x',
        displayName: 'Provider X',
        sourceMediaId: 'ext_abc',
      );
      expect(source.providerId, 'provider_x');
      expect(source.displayName, 'Provider X');
      expect(source.sourceMediaId, 'ext_abc');
      expect(source.sourceEpisodeId, isNull);
      expect(source.capabilities, isEmpty);
      expect(source.referenceMetadata, isNull);
    });

    test('can express provider capabilities', () {
      const source = MediaSource(
        providerId: 'provider_y',
        displayName: 'Provider Y',
        sourceMediaId: 'xyz',
        capabilities: {
          ProviderCapability.metadata,
          ProviderCapability.episodes,
        },
      );
      expect(
        source.capabilities,
        containsAll([
          ProviderCapability.metadata,
          ProviderCapability.episodes,
        ]),
      );
    });
  });

  // ── SearchResult ──────────────────────────────────────────────────────────

  group('SearchResult', () {
    test('associates normalized Media with provider identity', () {
      const result = SearchResult(
        media: Media(id: 'f1', title: 'Test Anime'),
        providerId: 'anilist',
        providerSpecificId: 'al_99',
        relevanceScore: 0.92,
      );
      expect(result.media.title, 'Test Anime');
      expect(result.providerId, 'anilist');
      expect(result.providerSpecificId, 'al_99');
      expect(result.relevanceScore, closeTo(0.92, 0.001));
    });

    test('relevanceScore is optional', () {
      const result = SearchResult(
        media: Media(id: 'f2', title: 'Another'),
        providerId: 'mal',
        providerSpecificId: 'mal_7',
      );
      expect(result.relevanceScore, isNull);
    });
  });

  // ── Recommendation ────────────────────────────────────────────────────────

  group('Recommendation', () {
    test('provider and reason are optional', () {
      const rec = Recommendation(
        media: Media(id: 'f3', title: 'Recommended Show'),
      );
      expect(rec.media.title, 'Recommended Show');
      expect(rec.providerId, isNull);
      expect(rec.reason, isNull);
    });

    test('can include provider and reason context', () {
      const rec = Recommendation(
        media: Media(id: 'f4', title: 'Trending'),
        providerId: 'anilist',
        reason: 'Trending this season',
      );
      expect(rec.providerId, 'anilist');
      expect(rec.reason, 'Trending this season');
    });
  });

  // ── RatingInfo ────────────────────────────────────────────────────────────

  group('RatingInfo', () {
    test('preserves original value and scale', () {
      const r = RatingInfo(value: 8.5, scale: 10.0);
      expect(r.value, 8.5);
      expect(r.scale, 10.0);
    });

    test('normalized computes from value/scale when normalizedValue is absent', () {
      const r = RatingInfo(value: 85, scale: 100);
      expect(r.normalized, closeTo(8.5, 0.001));
    });

    test('normalized returns explicit normalizedValue when provided', () {
      const r = RatingInfo(value: 85, scale: 100, normalizedValue: 8.7);
      // Explicit override takes precedence over computed value.
      expect(r.normalized, 8.7);
    });

    test('normalized returns null when scale is zero', () {
      const r = RatingInfo(value: 5, scale: 0);
      expect(r.normalized, isNull);
    });

    test('source is optional and defaults to null', () {
      const r = RatingInfo(value: 7.0, scale: 10.0);
      expect(r.source, isNull);
    });

    test('source records provider identity', () {
      const r = RatingInfo(value: 8.5, scale: 10.0, source: 'anilist');
      expect(r.source, 'anilist');
    });

    test('Media.rating accepts RatingInfo and preserves original scale', () {
      const media = Media(
        id: 'f5',
        title: 'Rated Show',
        rating: RatingInfo(value: 85, scale: 100, source: 'mal'),
      );
      expect(media.rating?.value, 85.0);
      expect(media.rating?.scale, 100.0);
      expect(media.rating?.source, 'mal');
      expect(media.rating?.normalized, closeTo(8.5, 0.001));
    });

    test('Media.rating is null when not provided', () {
      const media = Media(id: 'f6', title: 'Unrated');
      expect(media.rating, isNull);
    });
  });

  // ── ProviderIdentity ──────────────────────────────────────────────────────

  group('ProviderIdentity', () {
    test('stub satisfies the contract', () {
      const provider = _StubIdentityProvider();
      expect(provider.providerId, 'stub');
      expect(provider.displayName, 'Stub Provider');
      expect(provider.capabilities, isNotEmpty);
    });

    test('capabilities Set supports membership checks', () {
      const provider = _StubIdentityProvider();
      expect(provider.capabilities.contains(ProviderCapability.search), isTrue);
      expect(provider.capabilities.contains(ProviderCapability.metadata), isTrue);
      expect(
        provider.capabilities.contains(ProviderCapability.sourceDiscovery),
        isFalse,
      );
    });

    test('is assignable to ProviderIdentity reference', () {
      // Confirms the contract can be used polymorphically.
      final ProviderIdentity identity = const _StubIdentityProvider();
      expect(identity.providerId, isNotEmpty);
      expect(identity.displayName, isNotEmpty);
    });
  });
}