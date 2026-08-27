import '../media.dart';
import '../provider_id.dart';
import '../value_objects/provider_preference.dart';
import '../value_objects/search_result.dart';
import 'metadata_resolver.dart';

class CanonicalMetadataResolver implements MetadataResolver {
  CanonicalMetadataResolver({this.preference, this.lookupCanonicalId});

  final ProviderPreference? preference;

  /// Optional async callback to check if a provider mapping already exists in the DB.
  final Future<String?> Function(String providerId, String providerMediaId)? lookupCanonicalId;

  @override
  Future<List<ResolvedMedia>> resolve(List<ProviderSearchResult> providerResults) async {
    final clusters = <_MediaCluster>[];

    for (final providerResult in providerResults) {
      for (final media in providerResult.results) {
        // Pre-resolve the canonical ID if it exists in the database.
        String? knownCanonicalId;
        if (lookupCanonicalId != null && media.providerIds.isNotEmpty) {
           for (final pid in media.providerIds) {
             final cid = await lookupCanonicalId!(pid.provider, pid.id);
             if (cid != null) {
               knownCanonicalId = cid;
               break;
             }
           }
        }

        bool added = false;
        for (final cluster in clusters) {
          if (cluster.matches(media, knownCanonicalId)) {
            cluster.add(media, providerResult.provider.providerId, knownCanonicalId);
            added = true;
            break;
          }
        }
        if (!added) {
          clusters.add(_MediaCluster()..add(media, providerResult.provider.providerId, knownCanonicalId));
        }
      }
    }

    return clusters.map((c) => c.toResolvedMedia(preference)).toList();
  }

  @override
  Future<ResolvedMedia?> resolveSingle(String providerId, Media media) async {
    String? knownCanonicalId;
    if (lookupCanonicalId != null && media.providerIds.isNotEmpty) {
        for (final pid in media.providerIds) {
          final cid = await lookupCanonicalId!(pid.provider, pid.id);
          if (cid != null) {
            knownCanonicalId = cid;
            break;
          }
        }
    }
    final cluster = _MediaCluster()..add(media, providerId, knownCanonicalId);
    return cluster.toResolvedMedia(preference);
  }
}

class _MediaCluster {
  final List<Media> items = [];
  final Map<String, String> provenance = {};
  final Set<String> _providerKeys = {};
  String? canonicalId;

  void add(Media media, String sourceProviderId, String? dbCanonicalId) {
    items.add(media);
    for (final pid in media.providerIds) {
      provenance[pid.provider] = pid.id;
      _providerKeys.add('${pid.provider}:${pid.id}');
    }
    if (canonicalId == null && dbCanonicalId != null) {
      canonicalId = dbCanonicalId;
    }
  }

  bool matches(Media media, String? dbCanonicalId) {
    // 1. Match by DB canonical ID
    if (dbCanonicalId != null && canonicalId != null && dbCanonicalId == canonicalId) {
      return true;
    }

    // 2. Match by overlapping provider IDs from the objects themselves
    for (final pid in media.providerIds) {
      if (_providerKeys.contains('${pid.provider}:${pid.id}')) {
        return true;
      }
    }

    // 3. Strong match by title, year, format/episodes.
    for (final item in items) {
      if (_isStrongMatch(item, media)) {
        return true;
      }
    }
    return false;
  }

  bool _isStrongMatch(Media a, Media b) {
    if (a.title.toLowerCase() != b.title.toLowerCase()) return false;
    
    // If titles match, ensure seasons/years don't contradict.
    if (a.releaseYear != null && b.releaseYear != null && a.releaseYear != b.releaseYear) {
      return false;
    }

    // Don't merge movie with TV (inferred by episode count: 1 vs >1)
    if (a.totalEpisodeCount != null && b.totalEpisodeCount != null) {
       if (a.totalEpisodeCount == 1 && b.totalEpisodeCount! > 1) return false;
       if (b.totalEpisodeCount == 1 && a.totalEpisodeCount! > 1) return false;
    }

    return true;
  }

  ResolvedMedia toResolvedMedia(ProviderPreference? preference) {
    // Determine the base media using preference.
    Media? baseMedia;
    if (preference != null) {
      for (final prefId in preference.orderedProviderIds) {
        for (final item in items) {
          if (item.providerIds.any((p) => p.provider == prefId)) {
            baseMedia = item;
            break;
          }
        }
        if (baseMedia != null) break;
      }
    }
    baseMedia ??= items.first;

    // Merge provider IDs.
    final mergedIds = <ProviderId>[];
    final seen = <String>{};
    for (final item in items) {
      for (final pid in item.providerIds) {
        final key = '${pid.provider}:${pid.id}';
        if (!seen.contains(key)) {
          seen.add(key);
          mergedIds.add(pid);
        }
      }
    }

    // The canonical ID is either the DB mapping if known, or the base media's ID.
    final finalId = canonicalId ?? baseMedia.id;

    final canonicalMedia = Media(
      id: finalId,
      title: baseMedia.title,
      alternateTitles: baseMedia.alternateTitles,
      description: baseMedia.description,
      artworks: baseMedia.artworks,
      genres: baseMedia.genres,
      releaseYear: baseMedia.releaseYear,
      status: baseMedia.status,
      rating: baseMedia.rating,
      totalEpisodeCount: baseMedia.totalEpisodeCount,
      seasons: baseMedia.seasons,
      providerIds: mergedIds,
      provenance: baseMedia.provenance,
    );

    return ResolvedMedia(
      media: canonicalMedia,
      provenance: provenance,
    );
  }
}
