import 'media.dart';

/// A domain-level search result associating a normalized [Media] item with
/// the provider that returned it.
///
/// Multiple providers may return results for the same logical title.
/// A resolver layer is responsible for later merging duplicates into a
/// single canonical [Media] entry.
class SearchResult {
  const SearchResult({
    required this.media,
    required this.providerId,
    required this.providerSpecificId,
    this.relevanceScore,
  });

  /// The normalized media item from this result.
  final Media media;

  /// Identifier of the provider that returned this result.
  final String providerId;

  /// Provider-specific identifier for this result.
  final String providerSpecificId;

  /// Optional relevance/confidence score in the range 0.0–1.0.
  final double? relevanceScore;
}
