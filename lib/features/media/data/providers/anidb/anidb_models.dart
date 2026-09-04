import 'package:xml/xml.dart';

class AniDbAnime {
  final int id;
  final String? type;
  final int? episodeCount;
  final String? startDate;
  final String? endDate;
  final String? picture;
  final String? description;
  final double? rating;
  final List<AniDbTitle> titles;
  final List<AniDbEpisode> episodes;

  const AniDbAnime({
    required this.id,
    this.type,
    this.episodeCount,
    this.startDate,
    this.endDate,
    this.picture,
    this.description,
    this.rating,
    required this.titles,
    required this.episodes,
  });

  factory AniDbAnime.fromXml(XmlElement element) {
    final idStr = element.getAttribute('id');
    final id = idStr != null ? int.parse(idStr) : 0;

    final type = element.findElements('type').firstOrNull?.innerText;

    final epCountStr = element
        .findElements('episodecount')
        .firstOrNull
        ?.innerText;
    final episodeCount = epCountStr != null ? int.tryParse(epCountStr) : null;

    final startDate = element.findElements('startdate').firstOrNull?.innerText;
    final endDate = element.findElements('enddate').firstOrNull?.innerText;
    final picture = element.findElements('picture').firstOrNull?.innerText;
    final description = element
        .findElements('description')
        .firstOrNull
        ?.innerText;

    double? rating;
    final ratings = element.findElements('ratings').firstOrNull;
    if (ratings != null) {
      final permRatingStr = ratings
          .findElements('permanent')
          .firstOrNull
          ?.innerText;
      if (permRatingStr != null) {
        rating = double.tryParse(permRatingStr);
      }
    }

    final titlesElement = element.findElements('titles').firstOrNull;
    final titles = <AniDbTitle>[];
    if (titlesElement != null) {
      for (final titleElement in titlesElement.findElements('title')) {
        titles.add(AniDbTitle.fromXml(titleElement));
      }
    }

    final episodesElement = element.findElements('episodes').firstOrNull;
    final episodes = <AniDbEpisode>[];
    if (episodesElement != null) {
      for (final episodeElement in episodesElement.findElements('episode')) {
        episodes.add(AniDbEpisode.fromXml(episodeElement));
      }
    }

    return AniDbAnime(
      id: id,
      type: type,
      episodeCount: episodeCount,
      startDate: startDate,
      endDate: endDate,
      picture: picture,
      description: description,
      rating: rating,
      titles: titles,
      episodes: episodes,
    );
  }
}

class AniDbTitle {
  final String type;
  final String lang;
  final String text;

  const AniDbTitle({
    required this.type,
    required this.lang,
    required this.text,
  });

  factory AniDbTitle.fromXml(XmlElement element) {
    final type = element.getAttribute('type') ?? '';
    final lang = element.getAttribute('xml:lang') ?? '';
    final text = element.innerText;
    return AniDbTitle(type: type, lang: lang, text: text);
  }
}

class AniDbEpisode {
  final int id;
  final String? epNo;
  final String? type;
  final int? length;
  final String? airDate;
  final List<AniDbTitle> titles;

  const AniDbEpisode({
    required this.id,
    this.epNo,
    this.type,
    this.length,
    this.airDate,
    required this.titles,
  });

  factory AniDbEpisode.fromXml(XmlElement element) {
    final idStr = element.getAttribute('id');
    final id = idStr != null ? int.parse(idStr) : 0;

    final epnoElement = element.findElements('epno').firstOrNull;
    final epNo = epnoElement?.innerText;
    final type = epnoElement?.getAttribute('type');

    final lengthStr = element.findElements('length').firstOrNull?.innerText;
    final length = lengthStr != null ? int.tryParse(lengthStr) : null;

    final airDate = element.findElements('airdate').firstOrNull?.innerText;

    final titles = <AniDbTitle>[];
    for (final titleElement in element.findElements('title')) {
      titles.add(AniDbTitle.fromXml(titleElement));
    }

    return AniDbEpisode(
      id: id,
      epNo: epNo,
      type: type,
      length: length,
      airDate: airDate,
      titles: titles,
    );
  }
}
