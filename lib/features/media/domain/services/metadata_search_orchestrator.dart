import '../../../../core/error/app_error.dart';
import '../media.dart';
import '../provider_capability.dart';
import '../providers/metadata_provider.dart';
import '../value_objects/provider_preference.dart';
import '../value_objects/search_result.dart';
import 'provider_registry.dart';

/// Orchestrates search across multiple [MetadataProvider]s.
///
/// Provider failures are isolated: a timeout or error from one provider
/// does not prevent results from other providers from being returned.
///
/// Deduplication, fuzzy matching, and title normalisation are deferred
/// to a future phase.
class MetadataSearchOrchestrator {
  const MetadataSearchOrchestrator({required this.registry, this.preference});

  final ProviderRegistry registry;

  /// Optional preferred ordering of providers. When null, all eligible
  /// metadata providers are queried in registration order.
  final ProviderPreference? preference;

  /// Searches all eligible [MetadataProvider]s for [query] in parallel.
  ///
  /// Providers must advertise [ProviderCapability.search] to be included.
  /// Failures from individual providers are captured in
  /// [AggregatedSearchResult.failures] and do not propagate to callers.
  Future<AggregatedSearchResult> search(String query) async {
    final providers = _orderedSearchProviders();

    final successResults = <ProviderSearchResult>[];
    final failures = <ProviderFailure>[];

    await Future.wait(
      providers.map((provider) async {
        try {
          final results = await provider.search(query);
          successResults.add(
            ProviderSearchResult(provider: provider.identity, results: results),
          );
        } on AppError catch (e, st) {
          failures.add(
            ProviderFailure(
              provider: provider.identity,
              error: e,
              stackTrace: st,
            ),
          );
        } catch (e, st) {
          failures.add(
            ProviderFailure(
              provider: provider.identity,
              error: UnknownError(e.toString()),
              stackTrace: st,
            ),
          );
        }
      }),
    );

    return AggregatedSearchResult(
      providerResults: successResults,
      failures: failures,
    );
  }

  /// Searches a single named provider and returns its results directly.
  ///
  /// Returns null when the provider is not registered or does not support
  /// [ProviderCapability.search].
  Future<List<Media>?> searchWithProvider(
    String providerId,
    String query,
  ) async {
    final provider = registry.getMetadataProvider(providerId);
    if (provider == null ||
        !provider.identity.capabilities.contains(ProviderCapability.search)) {
      return null;
    }
    return provider.search(query);
  }

  // ── Private ───────────────────────────────────────────────────────────────

  List<MetadataProvider> _orderedSearchProviders() {
    final eligible = registry.metadataProvidersFor(ProviderCapability.search);

    final pref = preference;
    if (pref == null || eligible.isEmpty) return eligible;

    final idToProvider = {for (final p in eligible) p.identity.providerId: p};

    final ordered = <MetadataProvider>[];
    for (final id in pref.orderedProviderIds) {
      final p = idToProvider[id];
      if (p != null) ordered.add(p);
    }

    // Append any eligible providers not mentioned in the preference.
    final mentioned = pref.orderedProviderIds.toSet();
    for (final p in eligible) {
      if (!mentioned.contains(p.identity.providerId)) ordered.add(p);
    }

    return ordered;
  }
}
