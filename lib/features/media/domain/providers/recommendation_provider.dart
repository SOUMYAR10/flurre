import '../recommendation.dart';
import 'provider_identity.dart';

/// Contract for a provider that supplies recommendation data.
///
/// Implementations must only use legitimately accessible data from the
/// provider's public interface.
abstract class RecommendationProvider implements ProviderIdentity {
  /// Retrieve currently trending titles.
  Future<List<Recommendation>> getTrending();

  /// Retrieve popular titles.
  Future<List<Recommendation>> getPopular();

  /// Retrieve recommendations, optionally contextualized to a media item.
  ///
  /// If [forMediaId] is a Flurre-internal media ID, the provider may
  /// use its own mapped identifier to retrieve related content.
  Future<List<Recommendation>> getRecommended({String? forMediaId});
}