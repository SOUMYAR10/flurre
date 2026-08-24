import '../provider_capability.dart';
import '../providers/account_provider.dart';
import '../providers/episode_metadata_provider.dart';
import '../providers/metadata_provider.dart';
import '../providers/provider_identity.dart';
import '../providers/recommendation_provider.dart';
import '../providers/source_provider.dart';

/// Central registry for all Flurre providers.
///
/// Responsibilities:
/// - Register and unregister providers.
/// - Retrieve providers by ID.
/// - Filter providers by [ProviderCapability].
/// - Expose provider availability.
///
/// The registry performs no network requests and holds no credentials.
/// It is designed to be injected through Riverpod (see features/media/di/).
class ProviderRegistry {
  ProviderRegistry();

  final Map<String, MetadataProvider> _metadataProviders = {};
  final Map<String, EpisodeMetadataProvider> _episodeProviders = {};
  final Map<String, RecommendationProvider> _recommendationProviders = {};
  final Map<String, SourceProvider> _sourceProviders = {};
  final Map<String, AccountProvider> _accountProviders = {};

  // ── Registration ─────────────────────────────────────────────────────────

  void registerMetadataProvider(MetadataProvider provider) =>
      _metadataProviders[provider.identity.providerId] = provider;

  void registerEpisodeMetadataProvider(EpisodeMetadataProvider provider) =>
      _episodeProviders[provider.identity.providerId] = provider;

  void registerRecommendationProvider(RecommendationProvider provider) =>
      _recommendationProviders[provider.identity.providerId] = provider;

  void registerSourceProvider(SourceProvider provider) =>
      _sourceProviders[provider.identity.providerId] = provider;

  void registerAccountProvider(AccountProvider provider) =>
      _accountProviders[provider.identity.providerId] = provider;

  /// Removes a provider from ALL categories by its [providerId].
  void unregisterProvider(String providerId) {
    _metadataProviders.remove(providerId);
    _episodeProviders.remove(providerId);
    _recommendationProviders.remove(providerId);
    _sourceProviders.remove(providerId);
    _accountProviders.remove(providerId);
  }

  // ── Retrieval by ID ──────────────────────────────────────────────────────

  MetadataProvider? getMetadataProvider(String providerId) =>
      _metadataProviders[providerId];

  EpisodeMetadataProvider? getEpisodeMetadataProvider(String providerId) =>
      _episodeProviders[providerId];

  RecommendationProvider? getRecommendationProvider(String providerId) =>
      _recommendationProviders[providerId];

  SourceProvider? getSourceProvider(String providerId) =>
      _sourceProviders[providerId];

  AccountProvider? getAccountProvider(String providerId) =>
      _accountProviders[providerId];

  // ── List retrieval ───────────────────────────────────────────────────────

  List<MetadataProvider> get metadataProviders =>
      List.unmodifiable(_metadataProviders.values);

  List<EpisodeMetadataProvider> get episodeMetadataProviders =>
      List.unmodifiable(_episodeProviders.values);

  List<RecommendationProvider> get recommendationProviders =>
      List.unmodifiable(_recommendationProviders.values);

  List<SourceProvider> get sourceProviders =>
      List.unmodifiable(_sourceProviders.values);

  List<AccountProvider> get accountProviders =>
      List.unmodifiable(_accountProviders.values);

  // ── Capability filtering ─────────────────────────────────────────────────

  /// Returns metadata providers that declare [capability].
  List<MetadataProvider> metadataProvidersFor(ProviderCapability capability) =>
      _metadataProviders.values
          .where((p) => p.identity.capabilities.contains(capability))
          .toList();

  /// Returns recommendation providers that declare [capability].
  List<RecommendationProvider> recommendationProvidersFor(
          ProviderCapability capability) =>
      _recommendationProviders.values
          .where((p) => p.identity.capabilities.contains(capability))
          .toList();

  /// Returns account providers that declare [capability].
  List<AccountProvider> accountProvidersFor(ProviderCapability capability) =>
      _accountProviders.values
          .where((p) => p.identity.capabilities.contains(capability))
          .toList();

  // ── Identity listing ─────────────────────────────────────────────────────

  /// All registered [ProviderIdentity]s across every category.
  List<ProviderIdentity> get allIdentities => [
        ..._metadataProviders.values.map((p) => p.identity),
        ..._episodeProviders.values.map((p) => p.identity),
        ..._recommendationProviders.values.map((p) => p.identity),
        ..._sourceProviders.values.map((p) => p.identity),
        ..._accountProviders.values.map((p) => p.identity),
      ];

  /// Returns true when at least one provider of any type is registered.
  bool get hasProviders =>
      _metadataProviders.isNotEmpty ||
      _episodeProviders.isNotEmpty ||
      _recommendationProviders.isNotEmpty ||
      _sourceProviders.isNotEmpty ||
      _accountProviders.isNotEmpty;
}
