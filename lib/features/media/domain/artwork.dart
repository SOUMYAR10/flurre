/// The visual role of an artwork asset.
enum ArtworkType {
  poster,
  backdrop,
  thumbnail,
  logo,
  banner,
}

/// An immutable reference to a single artwork asset.
///
/// The [source] is a URL or provider-specific reference string.
/// Downloading or caching artwork is outside the domain layer.
class Artwork {
  const Artwork({
    required this.type,
    required this.source,
    this.width,
    this.height,
    this.providerHint,
  });

  final ArtworkType type;

  /// URL or provider-specific reference for the artwork.
  final String source;

  /// Width in pixels, when known.
  final int? width;

  /// Height in pixels, when known.
  final int? height;

  /// Optional hint indicating which provider supplied this artwork.
  final String? providerHint;
}
