import '../../../../core/error/app_error.dart';
import '../media.dart';
import '../providers/provider_identity.dart';

/// Successful results from a single provider during a search operation.
class ProviderSearchResult {
  const ProviderSearchResult({
    required this.provider,
    required this.results,
    this.relevanceScore,
  });

  /// Identity of the provider that returned these results.
  final ProviderIdentity provider;

  /// Ordered list of results as returned by the provider.
  final List<Media> results;

  /// Optional relevance or confidence score supplied by the provider.
  /// Null when the provider does not rank results.
  final double? relevanceScore;
}

/// Structured record of a provider failure during a multi-provider operation.
///
/// Failures are isolated — other providers' successes are preserved.
class ProviderFailure {
  const ProviderFailure({
    required this.provider,
    required this.error,
    this.stackTrace,
  });

  /// Identity of the provider that failed.
  final ProviderIdentity provider;

  /// Typed error from the [AppError] hierarchy.
  final AppError error;

  /// Stack trace for diagnostic purposes. May be null in production.
  final StackTrace? stackTrace;
}

/// Aggregated output from a multi-provider search operation.
///
/// Successful and failed providers are kept separate so callers can
/// display partial results while still surfacing diagnostic information.
class AggregatedSearchResult {
  const AggregatedSearchResult({
    required this.providerResults,
    this.failures = const [],
  });

  final List<ProviderSearchResult> providerResults;
  final List<ProviderFailure> failures;

  /// Flat list of all [Media] across all successful providers.
  List<Media> get allMedia =>
      providerResults.expand((r) => r.results).toList();

  bool get hasResults => providerResults.any((r) => r.results.isNotEmpty);
  bool get hasFailures => failures.isNotEmpty;
  bool get isPartial => hasResults && hasFailures;
}
