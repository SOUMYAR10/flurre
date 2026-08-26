import '../../domain/media.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../../domain/services/provider_registry.dart';

/// Production implementation of [RecommendationRepository].
///
/// Delegates to the first registered [RecommendationProvider] in the
/// [ProviderRegistry]. Returns empty lists when no provider is registered
/// or when the provider throws — individual section failures should never
/// crash the Home screen.
class DriftRecommendationRepository implements RecommendationRepository {
  DriftRecommendationRepository({required this.registry});

  final ProviderRegistry registry;

  @override
  Future<List<Media>> getTrending({int limit = 20}) async {
    final provider = registry.recommendationProviders.firstOrNull;
    if (provider == null) return [];
    try {
      return await provider.getTrending(limit: limit);
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<Media>> getPopular({int limit = 20}) async {
    final provider = registry.recommendationProviders.firstOrNull;
    if (provider == null) return [];
    try {
      return await provider.getPopular(limit: limit);
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<Media>> getSeasonal({int limit = 20}) async {
    final provider = registry.recommendationProviders.firstOrNull;
    if (provider == null) return [];
    try {
      return await provider.getSeasonal(limit: limit);
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<Media>> getRecommended({int limit = 20}) async {
    final provider = registry.recommendationProviders.firstOrNull;
    if (provider == null) return [];
    try {
      return await provider.getRecommended(limit: limit);
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<Media>> getRecentlyUpdated({int limit = 20}) async {
    final provider = registry.recommendationProviders.firstOrNull;
    if (provider == null) return [];
    try {
      return await provider.getRecentlyUpdated(limit: limit);
    } catch (_) {
      return [];
    }
  }
}
