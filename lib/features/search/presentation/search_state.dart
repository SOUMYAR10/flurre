import '../../media/domain/media.dart';

/// Immutable state hierarchy for the search screen.
///
/// The UI renders different layouts based on the active subtype.
/// Only normalized [Media] domain objects are exposed — no provider
/// DTOs or implementation details.
sealed class SearchState {
  const SearchState();
}

/// No search has been performed yet.
final class SearchInitial extends SearchState {
  const SearchInitial();
}

/// A search is in progress.
final class SearchLoading extends SearchState {
  const SearchLoading({required this.query});

  /// The query being searched — kept for retry and display purposes.
  final String query;
}

/// Search completed with results.
final class SearchSuccess extends SearchState {
  const SearchSuccess({
    required this.query,
    required this.results,
    this.provenance = const {},
    this.hasPartialFailures = false,
  });

  /// The query that produced these results.
  final String query;

  /// Normalized media results across all successful providers.
  final List<Media> results;

  /// Map of media ID to contributing provider names (e.g. {'mal', 'anilist'}).
  final Map<String, Set<String>> provenance;

  /// True when some (but not all) providers failed.
  /// The UI may choose to show a subtle warning.
  final bool hasPartialFailures;
}

/// Search completed with zero results.
final class SearchEmpty extends SearchState {
  const SearchEmpty({required this.query});

  /// The query that returned no results.
  final String query;
}

/// Search failed — all providers errored or an unexpected error occurred.
final class SearchError extends SearchState {
  const SearchError({required this.query, required this.message});

  /// The query that failed.
  final String query;

  /// User-friendly error message.
  final String message;
}

