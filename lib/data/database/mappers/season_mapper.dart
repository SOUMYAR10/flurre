import 'package:drift/drift.dart' show Value;

import '../app_database.dart';
import '../../../features/media/domain/provider_id.dart';
import '../../../features/media/domain/season.dart';

/// Maps between the [Season] domain model and Drift database row types.
abstract final class SeasonMapper {
  // ── To domain ─────────────────────────────────────────────────────────────

  static Season toDomain({
    required SeasonData data,
    List<ProviderIdData> providerIds = const [],
  }) {
    return Season(
      id: data.id,
      mediaId: data.mediaId,
      seasonNumber: data.seasonNumber,
      title: data.title,
      episodeCount: data.episodeCount,
      providerIds: providerIds.map(_toProviderId).toList(),
    );
  }

  // ── To database ───────────────────────────────────────────────────────────

  static SeasonsTableCompanion toRow({
    required Season season,
    required DateTime cachedAt,
  }) {
    return SeasonsTableCompanion.insert(
      id: season.id,
      mediaId: season.mediaId,
      seasonNumber: season.seasonNumber,
      title: Value(season.title),
      episodeCount: Value(season.episodeCount),
      cachedAt: cachedAt.toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
  }

  static List<ProviderIdsTableCompanion> toProviderIdRows({
    required String seasonId,
    required List<ProviderId> providerIds,
  }) {
    return providerIds
        .map(
          (p) => ProviderIdsTableCompanion.insert(
            entityType: 'season',
            entityId: seasonId,
            provider: p.provider,
            providerSpecificId: p.id,
            url: Value(p.url),
          ),
        )
        .toList();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  static ProviderId _toProviderId(ProviderIdData data) {
    return ProviderId(
      provider: data.provider,
      id: data.providerSpecificId,
      url: data.url,
    );
  }
}
