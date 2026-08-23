import '../media.dart';
import '../provider_id.dart';
import '../search_result.dart';
import 'provider_identity.dart';

/// Contract for a provider that supplies media metadata.
///
/// Implementations live in the data layer and must not expose
/// provider-specific DTOs through this interface.
///
/// A provider may implement a subset of operations; callers should check
/// [capabilities] before invoking optional methods.
abstract class MetadataProvider implements ProviderIdentity {
  /// Search for media by a free-text query string.
  ///
  /// Returns a list of [SearchResult]s, each preserving the originating
  /// provider identity for later deduplication.
  Future<List<SearchResult>> search(String query);

  /// Look up a [Media] item by a known [ProviderId].
  ///
  /// Returns null if the item is not found.
  Future<Media?> lookupById(ProviderId id);

  /// Retrieve full metadata for a provider-specific identifier string.
  ///
  /// Returns null if the item is not found.
  Future<Media?> getMetadata(String providerSpecificId);
}