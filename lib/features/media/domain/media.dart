import 'artwork.dart';
import 'media_provenance.dart';
import 'provider_id.dart';
import 'rating_info.dart';
import 'season.dart';

/// The airing/release status of a media title.
enum MediaStatus {
  ongoing,
  completed,
  hiatus,
  cancelled,
  upcoming,
  unknown,
}

/// The canonical, provider-agnostic Flurre representation of a media title.
///
/// A [Media] object is the normalized result of potentially combining
/// information from multiple metadata providers. It does not belong to
/// any single provider.
///
/// Provider-specific DTOs, API clients, and mappers live in the data layer
/// and must not leak into this model.
class Media {
  const Media({
    required this.id,
    required this.title,
    this.alternateTitles = const [],
    this.description,
    this.artworks = const [],
    this.genres = const [],
    this.releaseYear,
    this.status,
    this.rating,
    this.totalEpisodeCount,
    this.seasons = const [],
    this.providerIds = const [],
    this.provenance,
  });

  /// Stable Flurre-internal identifier for this media item.
  final String id;

  /// Canonical display title.
  final String title;

  /// Additional titles (romanized, native script, synonyms).
  final List<String> alternateTitles;

  /// Synopsis / description text.
  final String? description;

  /// Artwork assets associated with this title.
  final List<Artwork> artworks;

  /// Genre or tag labels.
  final List<String> genres;

  /// First broadcast/release year.
  final int? releaseYear;

  /// Airing/release status.
  final MediaStatus? status;

  /// Rating information preserving the original value, scale, and source.
  ///
  /// Use [RatingInfo.normalized] for cross-provider display and comparison.
  final RatingInfo? rating;

  /// Total episode count when known.
  final int? totalEpisodeCount;

  /// Seasons associated with this media.
  final List<Season> seasons;

  /// Provider-specific identifiers that map to this media item.
  final List<ProviderId> providerIds;

  /// Provenance information describing which provider supplied key fields.
  final MediaProvenance? provenance;
}