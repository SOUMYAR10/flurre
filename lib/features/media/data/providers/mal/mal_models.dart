class MalNode<T> {
  final T node;
  MalNode({required this.node});

  factory MalNode.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJsonT) {
    return MalNode(
      node: fromJsonT(json['node'] as Map<String, dynamic>),
    );
  }
}

class MalPagedResponse<T> {
  final List<MalNode<T>> data;
  final MalPaging? paging;

  MalPagedResponse({required this.data, this.paging});

  factory MalPagedResponse.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJsonT) {
    return MalPagedResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) => MalNode<T>.fromJson(e as Map<String, dynamic>, fromJsonT))
              .toList() ??
          [],
      paging: json['paging'] != null ? MalPaging.fromJson(json['paging'] as Map<String, dynamic>) : null,
    );
  }
}

class MalPaging {
  final String? next;
  final String? previous;

  MalPaging({this.next, this.previous});

  factory MalPaging.fromJson(Map<String, dynamic> json) {
    return MalPaging(
      next: json['next'] as String?,
      previous: json['previous'] as String?,
    );
  }
}

class MalAnime {
  final int id;
  final String title;
  final MalPicture? mainPicture;
  final MalAlternativeTitles? alternativeTitles;
  final String? synopsis;
  final double? mean;
  final String? mediaType;
  final String? status;
  final List<MalGenre>? genres;
  final int? numEpisodes;
  final int? averageEpisodeDuration; // in seconds
  final MalStartSeason? startSeason;
  final List<MalPicture>? pictures;

  MalAnime({
    required this.id,
    required this.title,
    this.mainPicture,
    this.alternativeTitles,
    this.synopsis,
    this.mean,
    this.mediaType,
    this.status,
    this.genres,
    this.numEpisodes,
    this.averageEpisodeDuration,
    this.startSeason,
    this.pictures,
  });

  factory MalAnime.fromJson(Map<String, dynamic> json) {
    return MalAnime(
      id: json['id'] as int,
      title: json['title'] as String,
      mainPicture: json['main_picture'] != null
          ? MalPicture.fromJson(json['main_picture'] as Map<String, dynamic>)
          : null,
      alternativeTitles: json['alternative_titles'] != null
          ? MalAlternativeTitles.fromJson(json['alternative_titles'] as Map<String, dynamic>)
          : null,
      synopsis: json['synopsis'] as String?,
      mean: (json['mean'] as num?)?.toDouble(),
      mediaType: json['media_type'] as String?,
      status: json['status'] as String?,
      genres: (json['genres'] as List<dynamic>?)
          ?.map((e) => MalGenre.fromJson(e as Map<String, dynamic>))
          .toList(),
      numEpisodes: json['num_episodes'] as int?,
      averageEpisodeDuration: json['average_episode_duration'] as int?,
      startSeason: json['start_season'] != null
          ? MalStartSeason.fromJson(json['start_season'] as Map<String, dynamic>)
          : null,
      pictures: (json['pictures'] as List<dynamic>?)
          ?.map((e) => MalPicture.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MalPicture {
  final String? medium;
  final String? large;

  MalPicture({this.medium, this.large});

  factory MalPicture.fromJson(Map<String, dynamic> json) {
    return MalPicture(
      medium: json['medium'] as String?,
      large: json['large'] as String?,
    );
  }
}

class MalAlternativeTitles {
  final List<String>? synonyms;
  final String? en;
  final String? ja;

  MalAlternativeTitles({this.synonyms, this.en, this.ja});

  factory MalAlternativeTitles.fromJson(Map<String, dynamic> json) {
    return MalAlternativeTitles(
      synonyms: (json['synonyms'] as List<dynamic>?)?.map((e) => e as String).toList(),
      en: json['en'] as String?,
      ja: json['ja'] as String?,
    );
  }
}

class MalGenre {
  final int id;
  final String name;

  MalGenre({required this.id, required this.name});

  factory MalGenre.fromJson(Map<String, dynamic> json) {
    return MalGenre(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

class MalStartSeason {
  final int year;
  final String season;

  MalStartSeason({required this.year, required this.season});

  factory MalStartSeason.fromJson(Map<String, dynamic> json) {
    return MalStartSeason(
      year: json['year'] as int,
      season: json['season'] as String,
    );
  }
}

