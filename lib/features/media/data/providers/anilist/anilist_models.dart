// Data transfer objects for the AniList GraphQL API.
//
// These classes are internal to the AniList data layer.
// They must not be used outside of this package; domain models are
// produced by [AnilistMapper].

// ── Title ────────────────────────────────────────────────────────────────────

class AnilistTitle {
  const AnilistTitle({
    this.romaji,
    this.english,
    this.native,
  });

  final String? romaji;
  final String? english;
  final String? native;

  factory AnilistTitle.fromJson(Map<String, dynamic> json) {
    return AnilistTitle(
      romaji: json['romaji'] as String?,
      english: json['english'] as String?,
      native: json['native'] as String?,
    );
  }
}

// ── Cover Image ──────────────────────────────────────────────────────────────

class AnilistCoverImage {
  const AnilistCoverImage({
    this.large,
    this.extraLarge,
  });

  final String? large;
  final String? extraLarge;

  factory AnilistCoverImage.fromJson(Map<String, dynamic> json) {
    return AnilistCoverImage(
      large: json['large'] as String?,
      extraLarge: json['extraLarge'] as String?,
    );
  }
}

// ── Airing Schedule Node ─────────────────────────────────────────────────────

class AnilistAiringNode {
  const AnilistAiringNode({
    required this.episode,
    required this.airingAt,
  });

  /// 1-based episode number.
  final int episode;

  /// Unix timestamp of when the episode aired.
  final int airingAt;

  factory AnilistAiringNode.fromJson(Map<String, dynamic> json) {
    return AnilistAiringNode(
      episode: json['episode'] as int,
      airingAt: json['airingAt'] as int,
    );
  }
}

// ── Airing Schedule ──────────────────────────────────────────────────────────

class AnilistAiringSchedule {
  const AnilistAiringSchedule({required this.nodes});

  final List<AnilistAiringNode> nodes;

  factory AnilistAiringSchedule.fromJson(Map<String, dynamic> json) {
    final rawNodes = json['nodes'] as List<dynamic>? ?? [];
    return AnilistAiringSchedule(
      nodes: rawNodes
          .cast<Map<String, dynamic>>()
          .map(AnilistAiringNode.fromJson)
          .toList(),
    );
  }
}

// ── Media ────────────────────────────────────────────────────────────────────

class AnilistMedia {
  const AnilistMedia({
    required this.id,
    required this.title,
    this.synonyms = const [],
    this.description,
    this.coverImage,
    this.bannerImage,
    this.genres = const [],
    this.averageScore,
    this.seasonYear,
    this.status,
    this.format,
    this.episodes,
    this.duration,
    this.airingSchedule,
  });

  /// AniList's integer media ID.
  final int id;
  final AnilistTitle title;

  /// Alternate titles / synonyms (e.g. original Japanese names, alternate spellings).
  final List<String> synonyms;

  /// Synopsis in plain text (HTML stripped by requesting asHtml: false).
  final String? description;

  final AnilistCoverImage? coverImage;
  final String? bannerImage;
  final List<String> genres;

  /// Rating on a 0–100 scale. Null when no scores have been submitted.
  final int? averageScore;

  /// The year the media started or is scheduled to start.
  final int? seasonYear;

  /// AniList status string: FINISHED | RELEASING | NOT_YET_RELEASED | CANCELLED | HIATUS
  final String? status;

  /// AniList format string: TV | TV_SHORT | MOVIE | SPECIAL | OVA | ONA | MUSIC
  final String? format;

  /// Total episode count, or null when unknown.
  final int? episodes;

  /// Average episode duration in minutes, or null when unknown.
  final int? duration;

  /// Airing schedule; present when the media query included the airingSchedule field.
  final AnilistAiringSchedule? airingSchedule;

  factory AnilistMedia.fromJson(Map<String, dynamic> json) {
    final rawSynonyms = json['synonyms'] as List<dynamic>? ?? [];
    final rawGenres = json['genres'] as List<dynamic>? ?? [];

    return AnilistMedia(
      id: json['id'] as int,
      title: AnilistTitle.fromJson(
          (json['title'] as Map<String, dynamic>?) ?? {}),
      synonyms: rawSynonyms.whereType<String>().toList(),
      description: json['description'] as String?,
      coverImage: json['coverImage'] != null
          ? AnilistCoverImage.fromJson(
              json['coverImage'] as Map<String, dynamic>)
          : null,
      bannerImage: json['bannerImage'] as String?,
      genres: rawGenres.whereType<String>().toList(),
      averageScore: json['averageScore'] as int?,
      seasonYear: json['seasonYear'] as int?,
      status: json['status'] as String?,
      format: json['format'] as String?,
      episodes: json['episodes'] as int?,
      duration: json['duration'] as int?,
      airingSchedule: json['airingSchedule'] != null
          ? AnilistAiringSchedule.fromJson(
              json['airingSchedule'] as Map<String, dynamic>)
          : null,
    );
  }
}

// ── Page response ─────────────────────────────────────────────────────────────

class AnilistPageMedia {
  const AnilistPageMedia({required this.mediaList});

  final List<AnilistMedia> mediaList;

  factory AnilistPageMedia.fromJson(Map<String, dynamic> json) {
    final raw = json['media'] as List<dynamic>? ?? [];
    return AnilistPageMedia(
      mediaList: raw
          .cast<Map<String, dynamic>>()
          .map(AnilistMedia.fromJson)
          .toList(),
    );
  }
}