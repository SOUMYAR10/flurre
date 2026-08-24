import '../media.dart';
import 'provider_identity.dart';

/// Contract for providers that supply media metadata and search.
abstract interface class MetadataProvider {
  /// Identity and capabilities of this provider.
  ProviderIdentity get identity;

  /// Searches the provider's catalogue for [query].
  ///
  /// Returns an empty list — never throws — when no results are found.
  /// Must throw an [AppError] subtype on network or parsing failures.
  Future<List<Media>> search(String query);

  /// Retrieves full metadata for a title by its provider-specific ID.
  ///
  /// Returns null when the title is not found.
  Future<Media?> getMedia(String providerMediaId);
}
