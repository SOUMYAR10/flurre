import 'package:drift/drift.dart' show Value;

import '../app_database.dart';
import '../../../features/media/domain/artwork.dart';
import '../../../features/media/domain/episode.dart';
import '../../../features/media/domain/provider_id.dart';

/// Maps between the [Episode] domain model and Drift database row types.
///
/// Note: [EpisodeData] intentionally has no playback URL field.
/// Source URLs are resolved at runtime by the source-provider layer.
abstract final class EpisodeMapper {
  // ── To domain ─────────────────────────────────────────────────────────────

  static Episode toDomain({
    required EpisodeData data,
    List<ProviderIdData> providerIds = const [],
  }) {
    return Episode(
      id: data.id,
      mediaId: data.mediaId,
      seasonId: data.seasonId,
      episodeNumber: data.episodeNumber,
      title: data.title,
      description: data.description,
      thumbnail: _decodeThumbnail(data),
      durationSeconds: data.durationSeconds,
      airDate: data.airDate,
      providerIds: providerIds.map(_toProviderId).toList(),
    );
  }

  // ── To database ───────────────────────────────────────────────────────────

  static EpisodesTableCompanion toRow({
    required Episode episode,
    required DateTime cachedAt,
  }) {
    return EpisodesTableCompanion.insert(
      id: episode.id,
      mediaId: episode.mediaId,
      seasonId: Value(episode.seasonId),
      episodeNumber: episode.episodeNumber,
      title: Value(episode.title),
      description: Value(episode.description),
      thumbnailSource: Value(episode.thumbnail?.source),
      thumbnailType: Value(episode.thumbnail?.type.name),
      thumbnailWidth: Value(episode.thumbnail?.width),
      thumbnailHeight: Value(episode.thumbnail?.height),
      thumbnailProviderHint: Value(episode.thumbnail?.providerHint),
      durationSeconds: Value(episode.durationSeconds),
      airDate: Value(episode.airDate),
      cachedAt: cachedAt.toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
  }

  static List<ProviderIdsTableCompanion> toProviderIdRows({
    required String episodeId,
    required List<ProviderId> providerIds,
  }) {
    return providerIds
        .map(
          (p) => ProviderIdsTableCompanion.insert(
            entityType: 'episode',
            entityId: episodeId,
            provider: p.provider,
            providerSpecificId: p.id,
            url: Value(p.url),
          ),
        )
        .toList();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  static Artwork? _decodeThumbnail(EpisodeData data) {
    final source = data.thumbnailSource;
    final type = data.thumbnailType;
    if (source == null || type == null) return null;
    return Artwork(
      type: ArtworkType.values.firstWhere(
        (t) => t.name == type,
        orElse: () => ArtworkType.thumbnail,
      ),
      source: source,
      width: data.thumbnailWidth,
      height: data.thumbnailHeight,
      providerHint: data.thumbnailProviderHint,
    );
  }

  static ProviderId _toProviderId(ProviderIdData data) {
    return ProviderId(
      provider: data.provider,
      id: data.providerSpecificId,
      url: data.url,
    );
  }
}
