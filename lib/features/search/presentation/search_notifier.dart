import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../media/di/media_providers.dart';
import '../../media/domain/repositories/metadata_repository.dart';
import '../../media/domain/services/metadata_search_orchestrator.dart';
import 'search_state.dart';

/// Riverpod provider for the search notifier.
///
/// Wired to [metadataSearchOrchestratorProvider] from the media DI layer.
final searchNotifierProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

/// Presentation-layer notifier that drives the search screen.
///
/// Depends on [MetadataSearchOrchestrator] through Riverpod — never calls
/// AniList or any provider directly.
class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() => const SearchInitial();

  /// The orchestrator is resolved lazily so that tests can override it.
  MetadataRepository get _repository => ref.read(metadataRepositoryProvider);

  /// Executes a search for [query].
  ///
  /// Empty or whitespace-only queries reset the state to [SearchInitial]
  /// without issuing any network request.
  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      state = const SearchInitial();
      return;
    }

    state = SearchLoading(query: trimmed);

    try {
      final aggregated = await _repository.search(trimmed);
      final resolvedList = await _repository.resolve(aggregated);
      final allMedia = resolvedList.map((r) => r.media).toList();

      if (allMedia.isEmpty && aggregated.hasFailures) {
        // Every provider failed — surface an error.
        final firstFailure = aggregated.failures.first;
        state = SearchError(
          query: trimmed,
          message: firstFailure.error.message,
        );
        return;
      }

      if (allMedia.isEmpty) {
        state = SearchEmpty(query: trimmed);
        return;
      }

      final provenance = <String, Set<String>>{};
      for (final r in resolvedList) {
        final providers = <String>{
          ...r.provenance.keys,
          ...r.media.providerIds.map((p) => p.provider),
        };
        provenance[r.media.id] = providers;
      }

      state = SearchSuccess(
        query: trimmed,
        results: allMedia,
        provenance: provenance,
        hasPartialFailures: aggregated.isPartial,
      );
    } catch (e) {
      state = SearchError(
        query: trimmed,
        message: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  /// Retries the last failed or empty search.
  ///
  /// No-op when the current state does not carry a query.
  Future<void> retry() async {
    final currentState = state;
    final query = switch (currentState) {
      SearchError(:final query) => query,
      SearchEmpty(:final query) => query,
      SearchLoading(:final query) => query,
      SearchSuccess(:final query) => query,
      SearchInitial() => null,
    };
    if (query != null) {
      await search(query);
    }
  }
}
