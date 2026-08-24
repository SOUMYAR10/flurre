/// The set of operations a provider may support.
///
/// Not every provider supports every capability.
/// Use this enum to guard access to optional provider operations before
/// calling them.
enum ProviderCapability {
  // ── Media capabilities ────────────────────────────────────────────────────
  search,
  metadata,
  artwork,
  episodes,
  recommendations,
  sourceDiscovery,

  // ── Account capabilities ──────────────────────────────────────────────────

  /// General account capability (implies at least one account sub-capability).
  account,

  /// Read access to account information.
  accountRead,

  /// Write access to account information.
  accountWrite,

  /// Read access to the user's watch/anime list.
  listRead,

  /// Write access to the user's watch/anime list.
  listWrite,

  /// Read access to per-episode watch progress.
  progressRead,

  /// Write access to per-episode watch progress.
  progressWrite,
}
