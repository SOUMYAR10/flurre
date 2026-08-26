class TenraiPagedResponse<T> {
  TenraiPagedResponse({
    required this.pagination,
    required this.data,
  });

  final TenraiPagination pagination;
  final List<T> data;

  factory TenraiPagedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return TenraiPagedResponse(
      pagination: TenraiPagination.fromJson(json['pagination'] as Map<String, dynamic>),
      data: (json['data'] as List<dynamic>)
          .map((e) => fromJsonT(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class TenraiPagination {
  TenraiPagination({
    required this.lastVisiblePage,
    required this.hasNextPage,
  });

  final int lastVisiblePage;
  final bool hasNextPage;

  factory TenraiPagination.fromJson(Map<String, dynamic> json) {
    return TenraiPagination(
      lastVisiblePage: json['last_visible_page'] as int? ?? 1,
      hasNextPage: json['has_next_page'] as bool? ?? false,
    );
  }
}

class TenraiSingleResponse<T> {
  TenraiSingleResponse({required this.data});

  final T data;

  factory TenraiSingleResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return TenraiSingleResponse(
      data: fromJsonT(json['data'] as Map<String, dynamic>),
    );
  }
}

class TenraiAnime {
  TenraiAnime({
    required this.malId,
    this.title,
    this.titleEnglish,
    this.titleJapanese,
    this.titleSynonyms = const [],
    this.images,
    this.synopsis,
    this.score,
    this.type,
    this.status,
    this.episodes,
    this.duration,
    this.genres = const [],
    this.aired,
    this.year,
    this.season,
  });

  final int malId;
  final String? title;
  final String? titleEnglish;
  final String? titleJapanese;
  final List<String> titleSynonyms;
  final TenraiImages? images;
  final String? synopsis;
  final double? score;
  final String? type;
  final String? status;
  final int? episodes;
  final String? duration;
  final List<TenraiGenre> genres;
  final TenraiAired? aired;
  final int? year;
  final String? season;

  factory TenraiAnime.fromJson(Map<String, dynamic> json) {
    return TenraiAnime(
      malId: json['mal_id'] as int,
      title: json['title'] as String?,
      titleEnglish: json['title_english'] as String?,
      titleJapanese: json['title_japanese'] as String?,
      titleSynonyms: (json['title_synonyms'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      images: json['images'] != null
          ? TenraiImages.fromJson(json['images'] as Map<String, dynamic>)
          : null,
      synopsis: json['synopsis'] as String?,
      score: (json['score'] as num?)?.toDouble(),
      type: json['type'] as String?,
      status: json['status'] as String?,
      episodes: json['episodes'] as int?,
      duration: json['duration'] as String?,
      genres: (json['genres'] as List<dynamic>?)
              ?.map((e) => TenraiGenre.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      aired: json['aired'] != null
          ? TenraiAired.fromJson(json['aired'] as Map<String, dynamic>)
          : null,
      year: json['year'] as int?,
      season: json['season'] as String?,
    );
  }
}

class TenraiImages {
  TenraiImages({this.jpg, this.webp});

  final TenraiImageUrls? jpg;
  final TenraiImageUrls? webp;

  factory TenraiImages.fromJson(Map<String, dynamic> json) {
    return TenraiImages(
      jpg: json['jpg'] != null
          ? TenraiImageUrls.fromJson(json['jpg'] as Map<String, dynamic>)
          : null,
      webp: json['webp'] != null
          ? TenraiImageUrls.fromJson(json['webp'] as Map<String, dynamic>)
          : null,
    );
  }
}

class TenraiImageUrls {
  TenraiImageUrls({
    this.imageUrl,
    this.smallImageUrl,
    this.largeImageUrl,
  });

  final String? imageUrl;
  final String? smallImageUrl;
  final String? largeImageUrl;

  factory TenraiImageUrls.fromJson(Map<String, dynamic> json) {
    return TenraiImageUrls(
      imageUrl: json['image_url'] as String?,
      smallImageUrl: json['small_image_url'] as String?,
      largeImageUrl: json['large_image_url'] as String?,
    );
  }
}

class TenraiGenre {
  TenraiGenre({required this.malId, required this.name});

  final int malId;
  final String name;

  factory TenraiGenre.fromJson(Map<String, dynamic> json) {
    return TenraiGenre(
      malId: json['mal_id'] as int,
      name: json['name'] as String,
    );
  }
}

class TenraiAired {
  TenraiAired({this.from});

  final String? from;

  factory TenraiAired.fromJson(Map<String, dynamic> json) {
    return TenraiAired(
      from: json['from'] as String?,
    );
  }
}

class TenraiEpisode {
  TenraiEpisode({
    required this.malId,
    this.title,
    this.titleJapanese,
    this.aired,
    this.synopsis,
    this.images,
  });

  final int malId;
  final String? title;
  final String? titleJapanese;
  final String? aired;
  final String? synopsis;
  final TenraiEpisodeImages? images;

  factory TenraiEpisode.fromJson(Map<String, dynamic> json) {
    return TenraiEpisode(
      malId: json['mal_id'] as int,
      title: json['title'] as String?,
      titleJapanese: json['title_japanese'] as String?,
      aired: json['aired'] as String?,
      synopsis: json['synopsis'] as String?,
      images: json['images'] != null
          ? TenraiEpisodeImages.fromJson(json['images'] as Map<String, dynamic>)
          : null,
    );
  }
}

class TenraiEpisodeImages {
  TenraiEpisodeImages({this.jpg});

  final TenraiEpisodeImageUrls? jpg;

  factory TenraiEpisodeImages.fromJson(Map<String, dynamic> json) {
    return TenraiEpisodeImages(
      jpg: json['jpg'] != null
          ? TenraiEpisodeImageUrls.fromJson(json['jpg'] as Map<String, dynamic>)
          : null,
    );
  }
}

class TenraiEpisodeImageUrls {
  TenraiEpisodeImageUrls({this.imageUrl});

  final String? imageUrl;

  factory TenraiEpisodeImageUrls.fromJson(Map<String, dynamic> json) {
    return TenraiEpisodeImageUrls(
      imageUrl: json['image_url'] as String?,
    );
  }
}
