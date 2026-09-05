import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/data/providers/anilist/anilist_client.dart';
import 'package:flurre/features/media/data/providers/anilist/anilist_mapper.dart';
import 'package:flurre/features/media/data/providers/anilist/anilist_models.dart';
import 'package:flurre/features/media/data/providers/anilist/anilist_provider.dart';
import 'package:flurre/features/media/domain/artwork.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flurre/features/media/domain/provider_capability.dart';
import 'package:flurre/features/media/domain/services/provider_registry.dart';

// ── Fake infrastructure ────────────────────────────────────────────────────────

/// Fake executor that returns pre-configured responses without hitting the network.
class _FakeExecutor implements AnilistExecutor {
  _FakeExecutor({this.response, this.error});

  final Map<String, dynamic>? response;
  final AppError? error;

  @override
  Future<Map<String, dynamic>> execute(
    String query, {
    Map<String, dynamic>? variables,
    String? token,
  }) async {
    if (error != null) throw error!;
    return response ?? {};
  }
}

/// Builds a fake AniList Page response wrapping a list of raw media maps.
Map<String, dynamic> _pageResponse(List<Map<String, dynamic>> mediaList) => {
  'Page': {'media': mediaList},
};

/// Builds a fake single-media response.
Map<String, dynamic> _mediaResponse(Map<String, dynamic> media) => {
  'Media': media,
};

/// Dio adapter returning canned responses without touching the network.
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter({this.statusCode = 200, this.payload, this.transportError});

  final int statusCode;

  /// JSON-encodable body (or raw String for non-JSON responses).
  final Object? payload;

  /// When set, [fetch] throws this to simulate transport failure.
  final DioException? transportError;

  Map<String, dynamic>? lastRequestBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (transportError != null) throw transportError!;
    // Capture the request body; the transformer may hand us either the
    // original map or its serialized JSON form depending on configuration.
    final rawBody = options.data;
    lastRequestBody = rawBody is String
        ? jsonDecode(rawBody) as Map<String, dynamic>
        : Map<String, dynamic>.from(rawBody! as Map);
    final content = payload is String ? payload as String : jsonEncode(payload);
    return ResponseBody.fromString(
      content,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// [AnilistClient] wired to a [_StubAdapter]-backed production executor.
AnilistClient _clientWith(_StubAdapter adapter) =>
    AnilistClient(DioAnilistExecutor(Dio()..httpClientAdapter = adapter));

// ── Sample DTO data ────────────────────────────────────────────────────────────

Map<String, dynamic> _sampleMediaJson({
  int id = 1,
  String? romaji = 'Shingeki no Kyojin',
  String? english = 'Attack on Titan',
  String? native = '進撃の巨人',
  List<String> synonyms = const ['AoT'],
  String? description = 'Epic story about <b>titans</b> &amp; humanity.',
  String? coverLarge = 'https://img.anilist.co/large.jpg',
  String? coverExtraLarge = 'https://img.anilist.co/xl.jpg',
  String? bannerImage = 'https://img.anilist.co/banner.jpg',
  List<String> genres = const ['Action', 'Drama'],
  int? averageScore = 84,
  int? seasonYear = 2013,
  String? status = 'FINISHED',
  String? format = 'TV',
  int? episodes = 25,
  int? duration = 24,
}) => {
  'id': id,
  'title': {'romaji': romaji, 'english': english, 'native': native},
  'synonyms': synonyms,
  'description': description,
  'coverImage': {'large': coverLarge, 'extraLarge': coverExtraLarge},
  'bannerImage': bannerImage,
  'genres': genres,
  'averageScore': averageScore,
  'seasonYear': seasonYear,
  'status': status,
  'format': format,
  'episodes': episodes,
  'duration': duration,
};

Map<String, dynamic> _sampleMediaJsonWithAiring({int id = 2}) => {
  ..._sampleMediaJson(id: id, episodes: 3),
  'airingSchedule': {
    'nodes': [
      {'episode': 1, 'airingAt': 1680000000},
      {'episode': 2, 'airingAt': 1680604800},
      {'episode': 3, 'airingAt': 1681209600},
    ],
  },
};

AnilistProvider _providerWith({
  Map<String, dynamic>? response,
  AppError? error,
}) {
  final executor = _FakeExecutor(response: response, error: error);
  final client = AnilistClient(executor);
  return AnilistProvider(client);
}

// ── Tests ──────────────────────────────────────────────────────────────────────

void main() {
  // ── 1. Provider identity ──────────────────────────────────────────────────

  group('AnilistProvider — identity', () {
    test('providerId is "anilist"', () {
      final p = _providerWith(response: {});
      expect(p.identity.providerId, 'anilist');
    });

    test('displayName is "AniList"', () {
      final p = _providerWith(response: {});
      expect(p.identity.displayName, 'AniList');
    });
  });

  // ── 2. Provider capabilities ──────────────────────────────────────────────

  group('AnilistProvider — capabilities', () {
    late AnilistProvider provider;

    setUp(() => provider = _providerWith(response: {}));

    test('advertises search capability', () {
      expect(
        provider.identity.capabilities.contains(ProviderCapability.search),
        isTrue,
      );
    });

    test('advertises metadata capability', () {
      expect(
        provider.identity.capabilities.contains(ProviderCapability.metadata),
        isTrue,
      );
    });

    test('advertises artwork capability', () {
      expect(
        provider.identity.capabilities.contains(ProviderCapability.artwork),
        isTrue,
      );
    });

    test('advertises episodes capability', () {
      expect(
        provider.identity.capabilities.contains(ProviderCapability.episodes),
        isTrue,
      );
    });

    test('advertises recommendations capability', () {
      expect(
        provider.identity.capabilities.contains(
          ProviderCapability.recommendations,
        ),
        isTrue,
      );
    });

    test('does NOT advertise account capability', () {
      expect(
        provider.identity.capabilities.contains(ProviderCapability.account),
        isFalse,
      );
    });

    test('does NOT advertise sourceDiscovery capability', () {
      expect(
        provider.identity.capabilities.contains(
          ProviderCapability.sourceDiscovery,
        ),
        isFalse,
      );
    });
  });

  // ── 3. Search — single result ─────────────────────────────────────────────

  group('AnilistProvider — search', () {
    test('maps single search result to Media', () async {
      final provider = _providerWith(
        response: _pageResponse([_sampleMediaJson()]),
      );

      final results = await provider.search('attack on titan');

      expect(results, hasLength(1));
      final media = results.first;
      expect(media.title, 'Attack on Titan');
      expect(media.providerIds.first.provider, 'anilist');
      expect(media.providerIds.first.id, '1');
    });

    // ── 4. Search — multiple results ─────────────────────────────────────────

    test('returns multiple results', () async {
      final provider = _providerWith(
        response: _pageResponse([
          _sampleMediaJson(id: 1),
          _sampleMediaJson(id: 2, english: 'Fullmetal Alchemist'),
          _sampleMediaJson(id: 3, english: 'Naruto'),
        ]),
      );

      final results = await provider.search('anime');
      expect(results, hasLength(3));
    });

    // ── 5. Empty search ────────────────────────────────────────────────────────

    test('returns empty list for blank query without calling API', () async {
      final provider = _providerWith(
        error: const NetworkError('Should not be called'),
      );
      final results = await provider.search('   ');
      expect(results, isEmpty);
    });

    test('returns empty list when API returns no media', () async {
      final provider = _providerWith(response: _pageResponse([]));
      final results = await provider.search('xyzxyzxyz');
      expect(results, isEmpty);
    });

    test('propagates NetworkError from executor', () async {
      final provider = _providerWith(
        error: const NetworkError('AniList: timeout'),
      );
      expect(() => provider.search('attack'), throwsA(isA<NetworkError>()));
    });
  });

  // ── 6. Media lookup ───────────────────────────────────────────────────────

  group('AnilistProvider — getMedia', () {
    test('returns mapped Media for valid ID', () async {
      final provider = _providerWith(
        response: _mediaResponse(_sampleMediaJson()),
      );

      final media = await provider.getMedia('1');
      expect(media, isNotNull);
      expect(media!.id, 'anilist:1');
      expect(media.title, 'Attack on Titan');
    });

    test('returns null when API returns null Media', () async {
      final provider = _providerWith(response: {'Media': null});
      final media = await provider.getMedia('99999');
      expect(media, isNull);
    });

    test('throws NetworkError for non-integer provider ID', () async {
      final provider = _providerWith(response: {});
      expect(
        () => provider.getMedia('not-an-int'),
        throwsA(isA<NetworkError>()),
      );
    });
  });

  // ── 7. Alternate title mapping ─────────────────────────────────────────────

  group('AnilistMapper — alternate titles', () {
    test('excludes canonical title from alternates', () {
      final dto = AnilistMedia.fromJson(
        _sampleMediaJson(
          english: 'Attack on Titan',
          romaji: 'Shingeki no Kyojin',
          native: '進撃の巨人',
        ),
      );
      final media = AnilistMapper.toMedia(dto);

      // Canonical is English; alternates must not repeat it.
      expect(media.title, 'Attack on Titan');
      expect(media.alternateTitles, isNot(contains('Attack on Titan')));
      expect(media.alternateTitles, contains('Shingeki no Kyojin'));
      expect(media.alternateTitles, contains('進撃の巨人'));
    });

    test('includes synonyms in alternate titles', () {
      final dto = AnilistMedia.fromJson(
        _sampleMediaJson(
          english: 'AoT',
          synonyms: ['Titan no Shingeki', 'SnK'],
        ),
      );
      final media = AnilistMapper.toMedia(dto);
      expect(media.alternateTitles, contains('Titan no Shingeki'));
      expect(media.alternateTitles, contains('SnK'));
    });

    test('falls back to romaji when English is null', () {
      final dto = AnilistMedia.fromJson(
        _sampleMediaJson(english: null, romaji: 'Kimetsu no Yaiba'),
      );
      final media = AnilistMapper.toMedia(dto);
      expect(media.title, 'Kimetsu no Yaiba');
    });

    test('falls back to native when English and romaji are null', () {
      final dto = AnilistMedia.fromJson(
        _sampleMediaJson(english: null, romaji: null, native: '鬼滅の刃'),
      );
      final media = AnilistMapper.toMedia(dto);
      expect(media.title, '鬼滅の刃');
    });
  });

  // ── 8. Artwork mapping ─────────────────────────────────────────────────────

  group('AnilistMapper — artwork', () {
    test('maps coverImage extraLarge as poster', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson());
      final media = AnilistMapper.toMedia(dto);

      final poster = media.artworks
          .where((a) => a.type == ArtworkType.poster)
          .toList();
      expect(poster, hasLength(1));
      expect(poster.first.source, 'https://img.anilist.co/xl.jpg');
      expect(poster.first.providerHint, 'anilist');
    });

    test('maps bannerImage as banner artwork', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson());
      final media = AnilistMapper.toMedia(dto);

      final banners = media.artworks
          .where((a) => a.type == ArtworkType.banner)
          .toList();
      expect(banners, hasLength(1));
      expect(banners.first.source, 'https://img.anilist.co/banner.jpg');
    });

    test('falls back to large cover when extraLarge is null', () {
      final dto = AnilistMedia.fromJson(
        _sampleMediaJson(
          coverExtraLarge: null,
          coverLarge: 'https://img.anilist.co/large.jpg',
        ),
      );
      final media = AnilistMapper.toMedia(dto);

      final poster = media.artworks
          .where((a) => a.type == ArtworkType.poster)
          .first;
      expect(poster.source, 'https://img.anilist.co/large.jpg');
    });

    test('no poster artwork when both cover URLs are null', () {
      final dto = AnilistMedia.fromJson(
        _sampleMediaJson(coverExtraLarge: null, coverLarge: null),
      );
      final media = AnilistMapper.toMedia(dto);

      final posters = media.artworks.where((a) => a.type == ArtworkType.poster);
      expect(posters, isEmpty);
    });

    test('no banner artwork when bannerImage is null', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(bannerImage: null));
      final media = AnilistMapper.toMedia(dto);

      final banners = media.artworks.where((a) => a.type == ArtworkType.banner);
      expect(banners, isEmpty);
    });
  });

  // ── 9. RatingInfo mapping ─────────────────────────────────────────────────

  group('AnilistMapper — rating', () {
    test('preserves original AniList score and 100.0 scale', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(averageScore: 84));
      final media = AnilistMapper.toMedia(dto);

      expect(media.rating, isNotNull);
      expect(media.rating!.value, 84.0);
      expect(media.rating!.scale, 100.0);
      expect(media.rating!.source, 'anilist');
    });

    test('normalized value is 8.4 for score 84', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(averageScore: 84));
      final media = AnilistMapper.toMedia(dto);
      expect(media.rating!.normalized, closeTo(8.4, 0.001));
    });

    test('rating is null when averageScore is null', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(averageScore: null));
      final media = AnilistMapper.toMedia(dto);
      expect(media.rating, isNull);
    });

    test('score 0 maps to normalized 0.0', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(averageScore: 0));
      final media = AnilistMapper.toMedia(dto);
      expect(media.rating!.value, 0.0);
      expect(media.rating!.normalized, closeTo(0.0, 0.001));
    });

    test('score 100 maps to normalized 10.0', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(averageScore: 100));
      final media = AnilistMapper.toMedia(dto);
      expect(media.rating!.normalized, closeTo(10.0, 0.001));
    });
  });

  // ── 10. Status/format mapping ─────────────────────────────────────────────

  group('AnilistMapper — status', () {
    test('FINISHED → MediaStatus.completed', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(status: 'FINISHED'));
      expect(AnilistMapper.toMedia(dto).status, MediaStatus.completed);
    });

    test('RELEASING → MediaStatus.ongoing', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(status: 'RELEASING'));
      expect(AnilistMapper.toMedia(dto).status, MediaStatus.ongoing);
    });

    test('NOT_YET_RELEASED → MediaStatus.upcoming', () {
      final dto = AnilistMedia.fromJson(
        _sampleMediaJson(status: 'NOT_YET_RELEASED'),
      );
      expect(AnilistMapper.toMedia(dto).status, MediaStatus.upcoming);
    });

    test('CANCELLED → MediaStatus.cancelled', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(status: 'CANCELLED'));
      expect(AnilistMapper.toMedia(dto).status, MediaStatus.cancelled);
    });

    test('HIATUS → MediaStatus.hiatus', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(status: 'HIATUS'));
      expect(AnilistMapper.toMedia(dto).status, MediaStatus.hiatus);
    });

    test('null/unknown status → MediaStatus.unknown', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(status: null));
      expect(AnilistMapper.toMedia(dto).status, MediaStatus.unknown);
    });

    test('unrecognized status string → MediaStatus.unknown', () {
      final dto = AnilistMedia.fromJson(
        _sampleMediaJson(status: 'FUTURE_VALUE'),
      );
      expect(AnilistMapper.toMedia(dto).status, MediaStatus.unknown);
    });
  });

  // ── 11. Episode / season mapping ──────────────────────────────────────────

  group('AnilistMapper — episodes', () {
    test('builds episodes from airing schedule with air dates', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJsonWithAiring(id: 2));
      final episodes = AnilistMapper.toEpisodes(dto);

      expect(episodes, hasLength(3));
      expect(episodes.first.episodeNumber, 1);
      expect(episodes.last.episodeNumber, 3);
      expect(episodes.first.airDate, isNotNull);
    });

    test('air dates are parsed from Unix timestamp correctly', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJsonWithAiring(id: 2));
      final episodes = AnilistMapper.toEpisodes(dto);
      // airingAt: 1680000000 → 2023-03-28
      expect(episodes.first.airDate!.year, 2023);
    });

    test('falls back to episode count when no airing schedule', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(episodes: 12));
      final episodes = AnilistMapper.toEpisodes(dto);

      expect(episodes, hasLength(12));
      expect(episodes.first.episodeNumber, 1);
      expect(episodes.last.episodeNumber, 12);
    });

    test('episodes are sorted by episode number', () {
      // Simulate out-of-order airing nodes.
      final json = {
        ..._sampleMediaJson(id: 3, episodes: null),
        'airingSchedule': {
          'nodes': [
            {'episode': 3, 'airingAt': 1681209600},
            {'episode': 1, 'airingAt': 1680000000},
            {'episode': 2, 'airingAt': 1680604800},
          ],
        },
      };
      final dto = AnilistMedia.fromJson(json);
      final episodes = AnilistMapper.toEpisodes(dto);

      expect(episodes.map((e) => e.episodeNumber).toList(), [1, 2, 3]);
    });

    test('returns empty list when episodes and schedule are both absent', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(episodes: null));
      expect(AnilistMapper.toEpisodes(dto), isEmpty);
    });

    test('ignores tail-only airing schedule, falls back to episode count', () {
      // AniList truncates schedules to the most recent ~25 nodes; a tail
      // that does not start at episode 1 must not become the episode list.
      final json = {
        ..._sampleMediaJson(id: 4, episodes: 12),
        'airingSchedule': {
          'nodes': [
            {'episode': 5, 'airingAt': 1680000000},
            {'episode': 6, 'airingAt': 1680604800},
          ],
        },
      };
      final episodes = AnilistMapper.toEpisodes(AnilistMedia.fromJson(json));

      expect(episodes, hasLength(12));
      expect(episodes.first.episodeNumber, 1);
      expect(
        episodes.first.airDate,
        isNull,
        reason: 'fallback skeleton episodes carry no air dates',
      );
    });

    test('tail-only schedule with unknown count returns empty list', () {
      final json = {
        ..._sampleMediaJson(id: 4, episodes: null),
        'airingSchedule': {
          'nodes': [
            {'episode': 1123, 'airingAt': 1680000000},
            {'episode': 1124, 'airingAt': 1680604800},
          ],
        },
      };
      expect(AnilistMapper.toEpisodes(AnilistMedia.fromJson(json)), isEmpty);
    });

    test(
      'schedule covering series start is used even with episode 0 nodes',
      () {
        // Episode 0 is used by AniList for recap/special airings.
        final json = {
          ..._sampleMediaJson(id: 6, episodes: null),
          'airingSchedule': {
            'nodes': [
              {'episode': 1, 'airingAt': 1680000000},
              {'episode': 0, 'airingAt': 1679900000},
              {'episode': 2, 'airingAt': 1680604800},
            ],
          },
        };
        final episodes = AnilistMapper.toEpisodes(AnilistMedia.fromJson(json));

        expect(episodes.map((e) => e.episodeNumber), containsAll([0, 1, 2]));
        expect(episodes.first.airDate, isNotNull);
      },
    );

    test('episode IDs include provider and episode number', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(episodes: 1));
      final episodes = AnilistMapper.toEpisodes(dto);
      expect(episodes.first.id, 'anilist:1:ep1');
    });

    test('getEpisode returns correct episode by number', () async {
      final provider = _providerWith(
        response: _mediaResponse(_sampleMediaJson(episodes: 3)),
      );

      final ep = await provider.getEpisode('1', 2);
      expect(ep, isNotNull);
      expect(ep!.episodeNumber, 2);
    });

    test('getEpisode returns null for out-of-range number', () async {
      final provider = _providerWith(
        response: _mediaResponse(_sampleMediaJson(episodes: 3)),
      );
      final ep = await provider.getEpisode('1', 99);
      expect(ep, isNull);
    });
  });

  // ── 12. GraphQL error handling ────────────────────────────────────────────

  group('AnilistProvider — GraphQL error handling', () {
    test('search propagates NetworkError on GraphQL error', () async {
      final provider = _providerWith(
        error: const NetworkError('AniList: Not Found'),
      );
      expect(() => provider.search('query'), throwsA(isA<NetworkError>()));
    });

    test('getMedia propagates NetworkError on GraphQL error', () async {
      final provider = _providerWith(
        error: const NetworkError('AniList: rate limited'),
      );
      expect(() => provider.getMedia('1'), throwsA(isA<NetworkError>()));
    });

    test('getTrending propagates NetworkError on failure', () async {
      final provider = _providerWith(
        error: const NetworkError('AniList: timeout'),
      );
      expect(() => provider.getTrending(), throwsA(isA<NetworkError>()));
    });
  });

  // ── 13. HTTP failure handling ─────────────────────────────────────────────

  group('AnilistProvider — HTTP failure handling', () {
    test('unknown error is wrapped as AppError', () async {
      final provider = _providerWith(
        error: const UnknownError('connection reset'),
      );
      expect(() => provider.search('test'), throwsA(isA<AppError>()));
    });
  });

  // ── 14. Malformed / missing optional fields ────────────────────────────────

  group('AnilistMapper — missing optional fields', () {
    test('description HTML is stripped', () {
      final dto = AnilistMedia.fromJson(
        _sampleMediaJson(description: '<b>Bold</b> text &amp; more.'),
      );
      final media = AnilistMapper.toMedia(dto);
      expect(media.description, 'Bold text & more.');
    });

    test('null description maps to null', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(description: null));
      expect(AnilistMapper.toMedia(dto).description, isNull);
    });

    test('null seasonYear maps to null releaseYear', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(seasonYear: null));
      expect(AnilistMapper.toMedia(dto).releaseYear, isNull);
    });

    test('null episodes maps to null totalEpisodeCount', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson(episodes: null));
      expect(AnilistMapper.toMedia(dto).totalEpisodeCount, isNull);
    });

    test('Media is constructed when all optional fields are null', () {
      final minimalJson = {
        'id': 42,
        'title': {'romaji': 'Minimal', 'english': null, 'native': null},
        'synonyms': <dynamic>[],
        'description': null,
        'coverImage': null,
        'bannerImage': null,
        'genres': <dynamic>[],
        'averageScore': null,
        'seasonYear': null,
        'status': null,
        'format': null,
        'episodes': null,
        'duration': null,
      };
      final dto = AnilistMedia.fromJson(minimalJson);
      final media = AnilistMapper.toMedia(dto);

      expect(media.id, 'anilist:42');
      expect(media.title, 'Minimal');
      expect(media.artworks, isEmpty);
      expect(media.rating, isNull);
      expect(media.description, isNull);
      expect(media.genres, isEmpty);
    });
  });

  // ── 15. Trending / popular / seasonal mapping ──────────────────────────────

  group('AnilistProvider — recommendations', () {
    test('getTrending returns mapped Media list', () async {
      final provider = _providerWith(
        response: _pageResponse([
          _sampleMediaJson(id: 1, english: 'Trending A'),
          _sampleMediaJson(id: 2, english: 'Trending B'),
        ]),
      );
      final results = await provider.getTrending(limit: 2);
      expect(results, hasLength(2));
      expect(
        results.map((m) => m.title),
        containsAll(['Trending A', 'Trending B']),
      );
    });

    test('getPopular returns mapped Media list', () async {
      final provider = _providerWith(
        response: _pageResponse([
          _sampleMediaJson(id: 10, english: 'Popular A'),
        ]),
      );
      final results = await provider.getPopular(limit: 1);
      expect(results, hasLength(1));
      expect(results.first.title, 'Popular A');
    });

    test('getSeasonal returns mapped Media list', () async {
      final provider = _providerWith(
        response: _pageResponse([
          _sampleMediaJson(id: 20, english: 'Seasonal A'),
        ]),
      );
      final results = await provider.getSeasonal(limit: 1);
      expect(results, hasLength(1));
    });

    test('getRecentlyUpdated returns mapped Media list', () async {
      final provider = _providerWith(
        response: _pageResponse([
          _sampleMediaJson(id: 30, english: 'Recent A'),
        ]),
      );
      final results = await provider.getRecentlyUpdated(limit: 1);
      expect(results, hasLength(1));
    });

    test('getRecommended returns empty list (requires auth)', () async {
      // Should never call the API, so error executor would surface any bug.
      final provider = _providerWith(
        error: const NetworkError('Should not call'),
      );
      final results = await provider.getRecommended();
      expect(results, isEmpty);
    });
  });

  // ── 16. Provider registration ──────────────────────────────────────────────

  group('AnilistProvider — registry registration', () {
    test('registers as MetadataProvider', () {
      final registry = ProviderRegistry();
      final provider = _providerWith(response: {});
      registry.registerMetadataProvider(provider);

      expect(registry.metadataProviders, hasLength(1));
      expect(registry.metadataProviders.first.identity.providerId, 'anilist');
    });

    test('registers as RecommendationProvider', () {
      final registry = ProviderRegistry();
      final provider = _providerWith(response: {});
      registry.registerRecommendationProvider(provider);

      expect(registry.recommendationProviders, hasLength(1));
    });

    test('registers as EpisodeMetadataProvider', () {
      final registry = ProviderRegistry();
      final provider = _providerWith(response: {});
      registry.registerEpisodeMetadataProvider(provider);

      expect(registry.episodeMetadataProviders, hasLength(1));
    });

    test(
      'same AnilistProvider instance can register in all three categories',
      () {
        final registry = ProviderRegistry();
        final provider = _providerWith(response: {});
        registry
          ..registerMetadataProvider(provider)
          ..registerRecommendationProvider(provider)
          ..registerEpisodeMetadataProvider(provider);

        expect(registry.metadataProviders, hasLength(1));
        expect(registry.recommendationProviders, hasLength(1));
        expect(registry.episodeMetadataProviders, hasLength(1));
      },
    );

    test('registry finds anilist by ID after registration', () {
      final registry = ProviderRegistry();
      final provider = _providerWith(response: {});
      registry.registerMetadataProvider(provider);

      expect(registry.getMetadataProvider('anilist'), isNotNull);
      expect(registry.getMetadataProvider('unknown'), isNull);
    });

    test('capability filter returns anilist for search capability', () {
      final registry = ProviderRegistry();
      final provider = _providerWith(response: {});
      registry.registerMetadataProvider(provider);

      final searchProviders = registry.metadataProvidersFor(
        ProviderCapability.search,
      );
      expect(searchProviders, hasLength(1));
      expect(searchProviders.first.identity.providerId, 'anilist');
    });
  });

  // ── AnilistModels — DTO parsing edge cases ────────────────────────────────

  group('AnilistMedia.fromJson — DTO parsing', () {
    test('parses synonyms as list of strings', () {
      final json = {
        ..._sampleMediaJson(),
        'synonyms': ['AoT', 'SnK'],
      };
      final dto = AnilistMedia.fromJson(json);
      expect(dto.synonyms, ['AoT', 'SnK']);
    });

    test('handles null synonyms gracefully', () {
      final json = {..._sampleMediaJson(), 'synonyms': null};
      final dto = AnilistMedia.fromJson(json);
      expect(dto.synonyms, isEmpty);
    });

    test('handles null genres gracefully', () {
      final json = {..._sampleMediaJson(), 'genres': null};
      final dto = AnilistMedia.fromJson(json);
      expect(dto.genres, isEmpty);
    });

    test('parses airing schedule nodes', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJsonWithAiring(id: 5));
      expect(dto.airingSchedule?.nodes, hasLength(3));
      expect(dto.airingSchedule?.nodes.first.episode, 1);
    });

    test('null airingSchedule is handled', () {
      final dto = AnilistMedia.fromJson(_sampleMediaJson());
      expect(dto.airingSchedule, isNull);
    });
  });

  // ── 17. DioAnilistExecutor — real-API HTTP contract ────────────────────────

  group('DioAnilistExecutor — request shape', () {
    test('sends GraphQL variables nested under "variables" key', () async {
      // Regression: AniList silently ignores variables flattened into the
      // top-level body and applies defaults instead.
      final adapter = _StubAdapter(
        payload: {
          'data': {
            'Page': {'media': []},
          },
        },
      );
      await _clientWith(adapter).searchMedia('cowboy bebop', perPage: 5);

      final body = adapter.lastRequestBody!;
      expect(body['query'], isA<String>());
      expect(body['variables'], {
        'search': 'cowboy bebop',
        'page': 1,
        'perPage': 5,
      });
      expect(body.containsKey('search'), isFalse);
      expect(body.containsKey('perPage'), isFalse);
    });
  });

  group('DioAnilistExecutor — response/error handling', () {
    test('404 "Not Found." resolves to empty data (getMedia → null)', () async {
      final adapter = _StubAdapter(
        statusCode: 404,
        payload: {
          'errors': [
            {'message': 'Not Found.', 'status': 404},
          ],
          'data': {'Media': null},
        },
      );
      final media = await _clientWith(adapter).getMedia(99999999);
      expect(media, isNull);
    });

    test('400 validation error surfaces the GraphQL message', () async {
      final adapter = _StubAdapter(
        statusCode: 400,
        payload: {
          'errors': [
            {
              'message':
                  'Field "media" argument "sort" requires type MediaSort.',
              'status': 400,
            },
          ],
          'data': null,
        },
      );
      await expectLater(
        _clientWith(adapter).getTrending(),
        throwsA(
          isA<NetworkError>().having(
            (e) => e.message,
            'message',
            contains('MediaSort'),
          ),
        ),
      );
    });

    test('HTTP 200 carrying an errors array throws NetworkError', () async {
      final adapter = _StubAdapter(
        payload: {
          'errors': [
            {'message': 'Something broke.', 'status': 500},
          ],
          'data': null,
        },
      );
      await expectLater(
        _clientWith(adapter).getPopular(),
        throwsA(
          isA<NetworkError>().having(
            (e) => e.message,
            'message',
            contains('Something broke.'),
          ),
        ),
      );
    });

    test('non-JSON body throws NetworkError instead of crashing', () async {
      final adapter = _StubAdapter(
        statusCode: 502,
        payload: '<html>Bad Gateway</html>',
      );
      await expectLater(
        _clientWith(adapter).getRecentlyUpdated(),
        throwsA(isA<NetworkError>()),
      );
    });

    test('transport failure wraps DioException as NetworkError', () async {
      final adapter = _StubAdapter(
        transportError: DioException(
          requestOptions: RequestOptions(path: 'https://graphql.anilist.co'),
          type: DioExceptionType.connectionError,
        ),
      );
      await expectLater(
        _clientWith(adapter).searchMedia('anything'),
        throwsA(isA<NetworkError>()),
      );
    });
  });
}
