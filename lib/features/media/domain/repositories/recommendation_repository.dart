import '../media.dart';

/// Abstraction over the recommendation provider layer.
///
/// Aggregates results from one or more [RecommendationProvider]s and
/// returns normalised domain results. Provider failures are isolated.
///
/// Future Home sections that source data through this repository:
/// - Trending
/// - Popular
/// - Seasonal
/// - Recommended
/// - Recently Updated
abstract interface class RecommendationRepository {
  Future<List<Media>> getTrending({int limit = 20});
  Future<List<Media>> getPopular({int limit = 20});
  Future<List<Media>> getSeasonal({int limit = 20});
  Future<List<Media>> getRecommended({int limit = 20});
  Future<List<Media>> getRecentlyUpdated({int limit = 20});
}
