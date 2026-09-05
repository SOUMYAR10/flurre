// Data transfer objects for the Crunchyroll undocumented Beta API.
//
// IMPORTANT: These endpoints are NOT part of any official Crunchyroll API.
// They are derived from network traffic analysis and third-party open-source
// projects such as crunchyroll-rs and CrunchyExporter. They may change or
// break without notice. All field names reflect the actual JSON keys returned
// by the API as observed in practice.
//
// These DTOs must not be used outside this provider package.
// Domain models are produced by [CrunchyrollMapper].

// ── Auth ─────────────────────────────────────────────────────────────────────

class CrunchyrollTokenResponse {
  const CrunchyrollTokenResponse({
    required this.accessToken,
    this.refreshToken,
    this.expiresIn,
    this.tokenType = 'Bearer',
    this.accountId,
    this.profileId,
  });

  final String accessToken;
  final String? refreshToken;
  final int? expiresIn;
  final String tokenType;
  final String? accountId;
  final String? profileId;

  factory CrunchyrollTokenResponse.fromJson(Map<String, dynamic> json) {
    return CrunchyrollTokenResponse(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
      expiresIn: json['expires_in'] as int?,
      tokenType: (json['token_type'] as String?) ?? 'Bearer',
      accountId: json['account_id'] as String?,
      profileId: json['profile_id'] as String?,
    );
  }
}

// ── Profile ───────────────────────────────────────────────────────────────────

class CrunchyrollProfile {
  const CrunchyrollProfile({
    required this.accountId,
    required this.profileId,
    this.username,
    this.email,
    this.avatar,
  });

  final String accountId;
  final String profileId;
  final String? username;
  final String? email;
  final String? avatar;

  factory CrunchyrollProfile.fromJson(Map<String, dynamic> json) {
    return CrunchyrollProfile(
      accountId: (json['account_id'] ?? json['external_id'] ?? '') as String,
      profileId: (json['profile_id'] ?? '') as String,
      username: json['username'] as String?,
      email: json['email'] as String?,
      avatar: _extractAvatar(json),
    );
  }

  static String? _extractAvatar(Map<String, dynamic> json) {
    final avatar = json['avatar'];
    String? raw;
    if (avatar == null) return null;
    if (avatar is String) {
      raw = avatar;
    } else if (avatar is Map<String, dynamic>) {
      raw =
          avatar['locked']?['medium']?['source'] as String? ??
          avatar['unlocked']?['medium']?['source'] as String?;
    }
    if (raw == null) return null;

    // If it's already an absolute URL, return it.
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }

    // If it's a bare asset key like "my-dress-up-marin-2-avatar.png",
    // construct the full CDN URL.
    if (raw.isNotEmpty && !raw.contains('/')) {
      return 'https://static.crunchyroll.com/assets/avatar/170x170/$raw';
    }

    // Otherwise, it's an invalid format — let UI show placeholder.
    return null;
  }
}

// ── Watch history ─────────────────────────────────────────────────────────────

/// A single watch-history event for one episode.
class CrunchyrollHistoryItem {
  const CrunchyrollHistoryItem({
    required this.id,
    required this.fullyWatched,
    this.playheadSeconds,
    this.durationSeconds,
    this.lastModified,
    this.seriesId,
    this.seriesTitle,
    this.episodeId,
    this.episodeTitle,
    this.episodeNumber,
    this.seasonId,
    this.seasonTitle,
    this.seasonNumber,
    this.thumbnail,
    this.seriesPoster,
  });

  /// Crunchyroll episode or media panel ID.
  final String id;

  final bool fullyWatched;

  /// Playhead position in seconds, if available.
  final int? playheadSeconds;

  /// Episode duration in seconds, if available.
  final int? durationSeconds;

  /// UTC timestamp of the last watch event.
  final DateTime? lastModified;

  // Series / title information
  final String? seriesId;
  final String? seriesTitle;
  final String? episodeId;
  final String? episodeTitle;
  final String? episodeNumber;
  final String? seasonId;
  final String? seasonTitle;
  final int? seasonNumber;
  final String? thumbnail;
  final String? seriesPoster;

  factory CrunchyrollHistoryItem.fromJson(Map<String, dynamic> json) {
    // The API nests episode metadata inside a `panel` object.
    final panel = json['panel'] as Map<String, dynamic>? ?? {};
    final episodeMeta =
        panel['episode_metadata'] as Map<String, dynamic>? ?? {};
    final seriesMeta = panel['series_metadata'] as Map<String, dynamic>? ?? {};

    // Prefer series_id from metadata; fall back to series_id top-level.
    final seriesId =
        (episodeMeta['series_id'] ??
                seriesMeta['series_id'] ??
                panel['series_id'] ??
                json['series_id'])
            as String?;

    final seriesTitle =
        (episodeMeta['series_title'] ??
                seriesMeta['title'] ??
                panel['series_title'])
            as String?;

    // last_modified is ISO-8601.
    DateTime? lastMod;
    final lm =
        json['date_played'] ?? json['last_modified'] ?? panel['last_modified'];
    if (lm is String) {
      lastMod = DateTime.tryParse(lm)?.toUtc();
    }

    // Images
    String? thumb;
    String? posterTall;
    final images = (panel['images'] as Map<String, dynamic>?);
    if (images != null) {
      final thumbList = images['thumbnail'] as List<dynamic>?;
      if (thumbList != null && thumbList.isNotEmpty) {
        final row = thumbList.first;
        if (row is List && row.isNotEmpty) {
          Map<String, dynamic>? best;
          int maxWidth = 0;
          for (final variant in row) {
            if (variant is Map<String, dynamic>) {
              final w = variant['width'] as int? ?? 0;
              if (w > maxWidth) {
                maxWidth = w;
                best = variant;
              }
            }
          }
          thumb = best?['source'] as String?;
        }
      }
      final posterList = images['poster_tall'] as List<dynamic>?;
      if (posterList != null && posterList.isNotEmpty) {
        final row = posterList.first;
        if (row is List && row.isNotEmpty) {
          Map<String, dynamic>? best;
          int maxWidth = 0;
          for (final variant in row) {
            if (variant is Map<String, dynamic>) {
              final w = variant['width'] as int? ?? 0;
              if (w > maxWidth) {
                maxWidth = w;
                best = variant;
              }
            }
          }
          posterTall = best?['source'] as String?;
        }
      }
    }

    return CrunchyrollHistoryItem(
      id: (json['id'] ?? panel['id'] ?? '') as String,
      fullyWatched:
          (json['fully_watched'] ?? json['completion_status'] == 'COMPLETED')
              as bool,
      playheadSeconds: _toInt(json['playhead']),
      durationSeconds: _toInt(
        episodeMeta['duration_ms'] != null
            ? (episodeMeta['duration_ms'] as int) ~/ 1000
            : null,
      ),
      lastModified: lastMod,
      seriesId: seriesId,
      seriesTitle: seriesTitle,
      episodeId: (panel['id'] ?? episodeMeta['episode_id']) as String?,
      episodeTitle: (panel['title'] ?? episodeMeta['title']) as String?,
      episodeNumber: episodeMeta['episode']?.toString(),
      seasonId: (episodeMeta['season_id']) as String?,
      seasonTitle: (episodeMeta['season_title']) as String?,
      seasonNumber: _toInt(episodeMeta['season_number']),
      thumbnail: thumb,
      seriesPoster: posterTall,
    );
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}

class CrunchyrollHistoryPage {
  const CrunchyrollHistoryPage({
    required this.items,
    this.total,
    this.nextPage,
  });

  final List<CrunchyrollHistoryItem> items;
  final int? total;
  final int? nextPage;

  factory CrunchyrollHistoryPage.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] as List<dynamic>? ?? [];
    return CrunchyrollHistoryPage(
      items: rawData
          .whereType<Map<String, dynamic>>()
          .map(CrunchyrollHistoryItem.fromJson)
          .toList(),
      total: json['total'] as int?,
      nextPage: json['next_page'] as int?,
    );
  }
}

// ── Watchlist ─────────────────────────────────────────────────────────────────

class CrunchyrollWatchlistItem {
  const CrunchyrollWatchlistItem({
    required this.id,
    this.title,
    this.seriesId,
    this.thumbnail,
    this.episodeCount,
    this.newContentCount,
    this.isPublic,
  });

  final String id;
  final String? title;
  final String? seriesId;
  final String? thumbnail;
  final int? episodeCount;
  final int? newContentCount;
  final bool? isPublic;

  factory CrunchyrollWatchlistItem.fromJson(Map<String, dynamic> json) {
    final panel = json['panel'] as Map<String, dynamic>? ?? json;
    final Map<String, dynamic> seriesMeta =
        panel['series_metadata'] as Map<String, dynamic>? ??
        panel['episode_metadata'] as Map<String, dynamic>? ??
        {};

    String? thumb;
    final images = panel['images'] as Map<String, dynamic>?;
    if (images != null) {
      final posterList = images['poster_tall'] as List<dynamic>?;
      if (posterList != null && posterList.isNotEmpty) {
        final row = posterList.first;
        if (row is List && row.isNotEmpty) {
          Map<String, dynamic>? best;
          int maxWidth = 0;
          for (final variant in row) {
            if (variant is Map<String, dynamic>) {
              final w = variant['width'] as int? ?? 0;
              if (w > maxWidth) {
                maxWidth = w;
                best = variant;
              }
            }
          }
          thumb = best?['source'] as String?;
        }
      }
    }

    return CrunchyrollWatchlistItem(
      id: (json['id'] ?? panel['id'] ?? '') as String,
      title:
          (seriesMeta['series_title'] ?? seriesMeta['title'] ?? panel['title'])
              as String?,
      seriesId:
          (seriesMeta['series_id'] ?? json['id'] ?? panel['id']) as String?,
      thumbnail: thumb,
      episodeCount: seriesMeta['episode_count'] as int?,
      newContentCount: json['new_content'] as int?,
      isPublic: json['is_public'] as bool?,
    );
  }
}

class CrunchyrollWatchlistPage {
  const CrunchyrollWatchlistPage({required this.items, this.total});

  final List<CrunchyrollWatchlistItem> items;
  final int? total;

  factory CrunchyrollWatchlistPage.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] ?? json['data']) as List<dynamic>? ?? [];
    return CrunchyrollWatchlistPage(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CrunchyrollWatchlistItem.fromJson)
          .toList(),
      total: json['total'] as int?,
    );
  }
}

// ── Crunchylists ──────────────────────────────────────────────────────────────

class CrunchyrollListSummary {
  const CrunchyrollListSummary({
    required this.listId,
    required this.title,
    this.modifiedAt,
    this.total,
    this.isPublic,
  });

  final String listId;
  final String title;
  final DateTime? modifiedAt;
  final int? total;
  final bool? isPublic;

  factory CrunchyrollListSummary.fromJson(Map<String, dynamic> json) {
    DateTime? modified;
    final m = json['modified_at'];
    if (m is String) modified = DateTime.tryParse(m)?.toUtc();

    return CrunchyrollListSummary(
      listId: (json['list_id'] ?? json['id'] ?? '') as String,
      title: (json['title'] ?? '') as String,
      modifiedAt: modified,
      total: json['total'] as int?,
      isPublic: json['is_public'] as bool?,
    );
  }
}

class CrunchyrollListsPage {
  const CrunchyrollListsPage({required this.lists, this.total});

  final List<CrunchyrollListSummary> lists;
  final int? total;

  factory CrunchyrollListsPage.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] ?? json['data']) as List<dynamic>? ?? [];
    return CrunchyrollListsPage(
      lists: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CrunchyrollListSummary.fromJson)
          .toList(),
      total: json['total'] as int?,
    );
  }
}

class CrunchyrollListItemDto {
  const CrunchyrollListItemDto({
    required this.listItemId,
    this.seriesId,
    this.title,
    this.thumbnail,
    this.listOrder,
  });

  final String listItemId;
  final String? seriesId;
  final String? title;
  final String? thumbnail;
  final int? listOrder;

  factory CrunchyrollListItemDto.fromJson(Map<String, dynamic> json) {
    final panel = json['panel'] as Map<String, dynamic>? ?? json;

    String? thumb;
    final images = panel['images'] as Map<String, dynamic>?;
    if (images != null) {
      final posterList = images['poster_tall'] as List<dynamic>?;
      if (posterList != null && posterList.isNotEmpty) {
        final row = posterList.first;
        if (row is List && row.isNotEmpty) {
          Map<String, dynamic>? best;
          int maxWidth = 0;
          for (final variant in row) {
            if (variant is Map<String, dynamic>) {
              final w = variant['width'] as int? ?? 0;
              if (w > maxWidth) {
                maxWidth = w;
                best = variant;
              }
            }
          }
          thumb = best?['source'] as String?;
        }
      }
    }

    return CrunchyrollListItemDto(
      listItemId: (json['list_item_id'] ?? json['id'] ?? '') as String,
      seriesId: (panel['id'] ?? json['id']) as String?,
      title: panel['title'] as String?,
      thumbnail: thumb,
      listOrder: json['list_order'] as int?,
    );
  }
}

class CrunchyrollListItemsPage {
  const CrunchyrollListItemsPage({required this.items, this.total});

  final List<CrunchyrollListItemDto> items;
  final int? total;

  factory CrunchyrollListItemsPage.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] ?? json['data']) as List<dynamic>? ?? [];
    return CrunchyrollListItemsPage(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CrunchyrollListItemDto.fromJson)
          .toList(),
      total: json['total'] as int?,
    );
  }
}
//  CMS (Metadata)

class CrunchyrollSeriesDto {
  const CrunchyrollSeriesDto({
    required this.id,
    required this.title,
    this.description,
    this.images,
    this.seasonTags = const [],
  });

  final String id;
  final String title;
  final String? description;
  final Map<String, dynamic>? images;
  final List<String> seasonTags;

  factory CrunchyrollSeriesDto.fromJson(Map<String, dynamic> json) {
    return CrunchyrollSeriesDto(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      images: json['images'] as Map<String, dynamic>?,
      seasonTags:
          (json['season_tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

class CrunchyrollSeasonDto {
  const CrunchyrollSeasonDto({
    required this.id,
    required this.seriesId,
    required this.seasonNumber,
    this.title,
    this.numberOfEpisodes,
  });

  final String id;
  final String seriesId;
  final int seasonNumber;
  final String? title;
  final int? numberOfEpisodes;

  factory CrunchyrollSeasonDto.fromJson(Map<String, dynamic> json) {
    return CrunchyrollSeasonDto(
      id: json['id'] as String? ?? '',
      seriesId: json['series_id'] as String? ?? '',
      seasonNumber: json['season_number'] as int? ?? 1,
      title: json['title'] as String?,
      numberOfEpisodes: json['number_of_episodes'] as int?,
    );
  }
}

class CrunchyrollEpisodeDto {
  const CrunchyrollEpisodeDto({
    required this.id,
    required this.seriesId,
    required this.seasonId,
    this.seasonNumber,
    required this.episodeNumber,
    this.title,
    this.description,
    this.images,
    this.durationSeconds,
    this.airDate,
  });

  final String id;
  final String seriesId;
  final String seasonId;
  final int? seasonNumber;
  final int episodeNumber;
  final String? title;
  final String? description;
  final Map<String, dynamic>? images;
  final int? durationSeconds;
  final DateTime? airDate;

  factory CrunchyrollEpisodeDto.fromJson(Map<String, dynamic> json) {
    DateTime? parsedAirDate;
    final ad = json['episode_air_date'] as String?;
    if (ad != null) parsedAirDate = DateTime.tryParse(ad)?.toUtc();

    int epNumber = 0;
    final epNumVal = json['episode_number'] ?? json['episode'];
    if (epNumVal is int) {
      epNumber = epNumVal;
    } else if (epNumVal is double) {
      epNumber = epNumVal.toInt();
    } else if (epNumVal is String) {
      epNumber = int.tryParse(epNumVal) ?? 0;
    }

    return CrunchyrollEpisodeDto(
      id: json['id'] as String? ?? '',
      seriesId: json['series_id'] as String? ?? '',
      seasonId: json['season_id'] as String? ?? '',
      seasonNumber: json['season_number'] as int?,
      episodeNumber: epNumber,
      title: json['title'] as String?,
      description: json['description'] as String?,
      images: json['images'] as Map<String, dynamic>?,
      durationSeconds: (json['duration_ms'] as int? ?? 0) ~/ 1000,
      airDate: parsedAirDate,
    );
  }
}
