import '../media.dart';
import '../provider_id.dart';
import '../value_objects/provider_preference.dart';
import '../value_objects/search_result.dart';
import 'metadata_resolver.dart';

class CanonicalMetadataResolver implements MetadataResolver {
  CanonicalMetadataResolver({this.preference, this.lookupCanonicalId});

  final ProviderPreference? preference;

  /// Optional async callback to check if a provider mapping already exists in the DB.
  final Future<String?> Function(String providerId, String providerMediaId)?
  lookupCanonicalId;

  @override
  Future<List<ResolvedMedia>> resolve(
    List<ProviderSearchResult> providerResults,
  ) async {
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
            cluster.add(
              media,
              providerResult.provider.providerId,
              knownCanonicalId,
            );
            added = true;
            break;
          }
        }
        if (!added) {
          clusters.add(
            _MediaCluster()..add(
              media,
              providerResult.provider.providerId,
              knownCanonicalId,
            ),
          );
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
    provenance[sourceProviderId] = media.id;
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
    if (dbCanonicalId != null &&
        canonicalId != null &&
        dbCanonicalId == canonicalId) {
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
    final aTitles = [
      a.title,
      ...a.alternateTitles,
    ].map((t) => t.toLowerCase().trim()).where((t) => t.isNotEmpty).toSet();
    final bTitles = [
      b.title,
      ...b.alternateTitles,
    ].map((t) => t.toLowerCase().trim()).where((t) => t.isNotEmpty).toSet();

    if (aTitles.intersection(bTitles).isEmpty) return false;

    // If titles match, ensure seasons/years don't contradict.
    if (a.releaseYear != null &&
        b.releaseYear != null &&
        a.releaseYear != b.releaseYear) {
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
    // Prefer items that have artwork or description if available
    baseMedia ??= items.firstWhere(
      (item) =>
          item.artworks.isNotEmpty ||
          (item.description != null && item.description!.isNotEmpty),
      orElse: () => items.first,
    );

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

    // Merge alternate titles
    final mergedAlternateTitles = <String>{
      ...baseMedia.alternateTitles,
      for (final item in items) ...item.alternateTitles,
      for (final item in items)
        if (item.title != baseMedia.title) item.title,
    }.toList();

    // The canonical ID is either the DB mapping if known, or the base media's ID.
    final finalId = canonicalId ?? baseMedia.id;

    final artworks = baseMedia.artworks.isNotEmpty
        ? baseMedia.artworks
        : items.expand((i) => i.artworks).toList();

    final description =
        baseMedia.description ??
        items
            .map((i) => i.description)
            .firstWhere((d) => d != null && d.isNotEmpty, orElse: () => null);

    final canonicalMedia = Media(
      id: finalId,
      title: baseMedia.title,
      alternateTitles: mergedAlternateTitles,
      description: description,
      artworks: artworks,
      genres: baseMedia.genres.isNotEmpty
          ? baseMedia.genres
          : items.expand((i) => i.genres).toSet().toList(),
      releaseYear:
          baseMedia.releaseYear ??
          items
              .map((i) => i.releaseYear)
              .firstWhere((y) => y != null, orElse: () => null),
      status:
          baseMedia.status ??
          items
              .map((i) => i.status)
              .firstWhere((s) => s != null, orElse: () => null),
      rating:
          baseMedia.rating ??
          items
              .map((i) => i.rating)
              .firstWhere((r) => r != null, orElse: () => null),
      totalEpisodeCount:
          baseMedia.totalEpisodeCount ??
          items
              .map((i) => i.totalEpisodeCount)
              .firstWhere((c) => c != null, orElse: () => null),
      seasons: baseMedia.seasons.isNotEmpty
          ? baseMedia.seasons
          : items.expand((i) => i.seasons).toList(),
      providerIds: mergedIds,
      provenance: baseMedia.provenance,
    );

    return ResolvedMedia(media: canonicalMedia, provenance: provenance);
  }
}
