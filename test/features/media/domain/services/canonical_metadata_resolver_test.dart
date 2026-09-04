import 'package:flutter_test/flutter_test.dart';
import 'package:flurre/features/media/domain/media.dart';
import 'package:flurre/features/media/domain/provider_id.dart';
import 'package:flurre/features/media/domain/providers/provider_identity.dart';
import 'package:flurre/features/media/domain/services/canonical_metadata_resolver.dart';
import 'package:flurre/features/media/domain/value_objects/provider_preference.dart';
import 'package:flurre/features/media/domain/value_objects/search_result.dart';

void main() {
  group('CanonicalMetadataResolver', () {
    Media createMedia(
      String id,
      String title,
      List<ProviderId> pids, {
      int? year,
      int? episodes,
    }) {
      return Media(
        id: id,
        title: title,
        providerIds: pids,
        releaseYear: year,
        totalEpisodeCount: episodes,
      );
    }

    test('groups exact title match', () async {
      final resolver = CanonicalMetadataResolver();

      final m1 = createMedia(
        'ani:1',
        'Attack on Titan',
        [ProviderId(provider: 'anilist', id: '1')],
        year: 2013,
        episodes: 25,
      );
      final m2 = createMedia(
        'mal:1',
        'Attack on Titan',
        [ProviderId(provider: 'mal', id: '1')],
        year: 2013,
        episodes: 25,
      );

      final results = await resolver.resolve([
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'anilist',
            displayName: 'AniList',
            capabilities: {},
          ),
          results: [m1],
        ),
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'mal',
            displayName: 'MAL',
            capabilities: {},
          ),
          results: [m2],
        ),
      ]);

      expect(results, hasLength(1));
      expect(results.first.media.providerIds, hasLength(2));
    });

    test('does not group different seasons', () async {
      final resolver = CanonicalMetadataResolver();

      final m1 = createMedia('ani:1', 'Attack on Titan', [
        ProviderId(provider: 'anilist', id: '1'),
      ], year: 2013);
      final m2 = createMedia('mal:1', 'Attack on Titan Season 2', [
        ProviderId(provider: 'mal', id: '2'),
      ], year: 2017);

      final results = await resolver.resolve([
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'anilist',
            displayName: 'AniList',
            capabilities: {},
          ),
          results: [m1],
        ),
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'mal',
            displayName: 'MAL',
            capabilities: {},
          ),
          results: [m2],
        ),
      ]);

      expect(results, hasLength(2));
    });

    test('groups by cross-reference', () async {
      final resolver = CanonicalMetadataResolver();

      final m1 = createMedia('ani:1', 'AoT', [
        ProviderId(provider: 'anilist', id: '1'),
      ]);
      final m2 = createMedia('tenrai:1', 'Shingeki no Kyojin', [
        ProviderId(provider: 'tenrai', id: '1'),
        ProviderId(provider: 'anilist', id: '1'),
      ]);

      final results = await resolver.resolve([
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'anilist',
            displayName: 'AniList',
            capabilities: {},
          ),
          results: [m1],
        ),
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'tenrai',
            displayName: 'Tenrai',
            capabilities: {},
          ),
          results: [m2],
        ),
      ]);

      expect(results, hasLength(1));
      expect(results.first.media.providerIds.length, 2);
    });

    test('groups by lookup callback (existing DB mapping)', () async {
      final resolver = CanonicalMetadataResolver(
        lookupCanonicalId: (provider, id) async {
          if (provider == 'mal' && id == '10') return 'db-canonical-1';
          if (provider == 'anilist' && id == '20') return 'db-canonical-1';
          return null;
        },
      );

      final m1 = createMedia('ani:20', 'Title 1', [
        ProviderId(provider: 'anilist', id: '20'),
      ]);
      final m2 = createMedia('mal:10', 'Title 2 (different)', [
        ProviderId(provider: 'mal', id: '10'),
      ]);

      final results = await resolver.resolve([
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'anilist',
            displayName: 'AniList',
            capabilities: {},
          ),
          results: [m1],
        ),
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'mal',
            displayName: 'MAL',
            capabilities: {},
          ),
          results: [m2],
        ),
      ]);

      expect(results, hasLength(1));
      expect(results.first.media.id, 'db-canonical-1');
    });

    test('uses provider preference for base media', () async {
      final resolver = CanonicalMetadataResolver(
        preference: const ProviderPreference(
          primaryProviderId: 'mal',
          secondaryProviderIds: ['anilist'],
        ),
      );

      final m1 = createMedia('ani:1', 'AniList Title', [
        ProviderId(provider: 'anilist', id: '1'),
      ]);
      final m2 = createMedia('mal:1', 'MAL Title', [
        ProviderId(provider: 'mal', id: '1'),
      ]);

      final results = await resolver.resolve([
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'anilist',
            displayName: 'AniList',
            capabilities: {},
          ),
          results: [m1],
        ),
        ProviderSearchResult(
          provider: const ProviderIdentity(
            providerId: 'mal',
            displayName: 'MAL',
            capabilities: {},
          ),
          results: [m2],
        ),
      ]);

      expect(results, hasLength(2));
    });

    test(
      'uses provider preference for base media (with cross-reference)',
      () async {
        final resolver = CanonicalMetadataResolver(
          preference: const ProviderPreference(
            primaryProviderId: 'mal',
            secondaryProviderIds: ['anilist'],
          ),
        );

        final m1 = createMedia('ani:1', 'AniList Title', [
          ProviderId(provider: 'anilist', id: '1'),
        ]);
        final m2 = createMedia('mal:1', 'MAL Title', [
          ProviderId(provider: 'mal', id: '1'),
          ProviderId(provider: 'anilist', id: '1'),
        ]);

        final results = await resolver.resolve([
          ProviderSearchResult(
            provider: const ProviderIdentity(
              providerId: 'anilist',
              displayName: 'AniList',
              capabilities: {},
            ),
            results: [m1],
          ),
          ProviderSearchResult(
            provider: const ProviderIdentity(
              providerId: 'mal',
              displayName: 'MAL',
              capabilities: {},
            ),
            results: [m2],
          ),
        ]);

        expect(results, hasLength(1));
        expect(results.first.media.title, 'MAL Title');
      },
    );
  });
}
