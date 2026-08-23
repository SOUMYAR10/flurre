/// The set of operations a provider may support.
///
/// Not every provider supports every capability.
/// Use this enum to guard access to optional provider operations before
/// calling them.
enum ProviderCapability {
  search,
  metadata,
  artwork,
  episodes,
  recommendations,
  sourceDiscovery,
}
