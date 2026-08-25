import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../app_database.dart';
import '../../../features/media/domain/artwork.dart';
import '../../../features/media/domain/media.dart';
import '../../../features/media/domain/provider_id.dart';
import '../../../features/media/domain/rating_info.dart';
import '../../../features/media/domain/season.dart';

/// Maps between the [Media] domain model and Drift database row types.
///
/// The domain layer must not import this file. All Drift types stay
/// within [lib/data/].
abstract final class MediaMapper {
  // ── To domain ─────────────────────────────────────────────────────────────

  static Media toDomain({
    required MediaCacheData data,
    required List<ProviderIdData> providerIds,
    required List<ArtworkData> artworks,
    List<Season> seasons = const [],
  }) {
    return Media(
      id: data.id,
      title: data.title,
      alternateTitles: _decodeStringList(data.alternateTitles),
      description: data.description,
      genres: _decodeStringList(data.genres),
      releaseYear: data.releaseYear,
      status: _decodeStatus(data.status),
      rating: _decodeRating(data),
      totalEpisodeCount: data.totalEpisodeCount,
      providerIds: providerIds.map(_toProviderId).toList(),
      artworks: artworks.map(_toArtwork).toList(),
      seasons: seasons,
    );
  }

  // ── To database ───────────────────────────────────────────────────────────

  /// Converts [media] to a [MediaCacheTableCompanion] ready for upsert.
  ///
  /// [cachedAt] should be the time the data was fetched from the provider.
  static MediaCacheTableCompanion toRow({
    required Media media,
    required DateTime cachedAt,
  }) {
    return MediaCacheTableCompanion.insert(
      id: media.id,
      title: media.title,
      alternateTitles: Value(_encodeStringList(media.alternateTitles)),
      description: Value(media.description),
      genres: Value(_encodeStringList(media.genres)),
      releaseYear: Value(media.releaseYear),
      status: Value(_encodeStatus(media.status)),
      ratingValue: Value(media.rating?.value),
      ratingScale: Value(media.rating?.scale),
      ratingNormalizedValue: Value(media.rating?.normalizedValue),
      ratingSource: Value(media.rating?.source),
      totalEpisodeCount: Value(media.totalEpisodeCount),
      cachedAt: cachedAt.toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
  }

  /// Converts a media's [providerIds] to companion rows.
  static List<ProviderIdsTableCompanion> toProviderIdRows({
    required String mediaId,
    required List<ProviderId> providerIds,
  }) {
    return providerIds
        .map(
          (p) => ProviderIdsTableCompanion.insert(
            entityType: 'media',
            entityId: mediaId,
            provider: p.provider,
            providerSpecificId: p.id,
            url: Value(p.url),
          ),
        )
        .toList();
  }

  /// Converts a media's [artworks] to companion rows.
  static List<ArtworksTableCompanion> toArtworkRows({
    required String mediaId,
    required List<Artwork> artworks,
  }) {
    return artworks
        .map(
          (a) => ArtworksTableCompanion.insert(
            mediaId: mediaId,
            type: a.type.name,
            source: a.source,
            width: Value(a.width),
            height: Value(a.height),
            providerHint: Value(a.providerHint),
          ),
        )
        .toList();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  static List<String> _decodeStringList(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is List) return decoded.cast<String>();
    } catch (_) {}
    return const [];
  }

  static String _encodeStringList(List<String> list) => jsonEncode(list);

  static MediaStatus? _decodeStatus(String? value) {
    if (value == null) return null;
    return MediaStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => MediaStatus.unknown,
    );
  }

  static String? _encodeStatus(MediaStatus? status) => status?.name;

  static RatingInfo? _decodeRating(MediaCacheData data) {
    final value = data.ratingValue;
    final scale = data.ratingScale;
    if (value == null || scale == null) return null;
    return RatingInfo(
      value: value,
      scale: scale,
      normalizedValue: data.ratingNormalizedValue,
      source: data.ratingSource,
    );
  }

  static ProviderId _toProviderId(ProviderIdData data) {
    return ProviderId(
      provider: data.provider,
      id: data.providerSpecificId,
      url: data.url,
    );
  }

  static Artwork _toArtwork(ArtworkData data) {
    return Artwork(
      type: ArtworkType.values.firstWhere(
        (t) => t.name == data.type,
        orElse: () => ArtworkType.poster,
      ),
      source: data.source,
      width: data.width,
      height: data.height,
      providerHint: data.providerHint,
    );
  }
}
