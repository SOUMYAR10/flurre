import '../media.dart';
import 'provider_identity.dart';

/// Contract for providers that supply recommendation and discovery lists.
abstract interface class RecommendationProvider {
  ProviderIdentity get identity;

  Future<List<Media>> getTrending({int limit = 20});
  Future<List<Media>> getPopular({int limit = 20});
  Future<List<Media>> getSeasonal({int limit = 20});
  Future<List<Media>> getRecommended({int limit = 20});
  Future<List<Media>> getRecentlyUpdated({int limit = 20});
}
