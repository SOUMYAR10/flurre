/// Freshness classification for a cached metadata record.
enum CacheState {
  /// No cached record exists — the provider must be contacted.
  missing,

  /// A cached record exists and is within the TTL — serve it directly.
  fresh,

  /// A cached record exists but is older than the TTL — attempt a refresh.
  stale,
}

/// Decides whether cached metadata may be served without contacting a
/// provider.
///
/// This is the single place where cache-age comparison happens; repository
/// methods only consume [classify]. All timestamps are UTC.
///
/// The default TTL (24h) reflects that catalogue metadata changes slowly.
/// Adjust via the constructor if providers turn out to be noisier.
class MetadataCachePolicy {
  const MetadataCachePolicy({this.ttl = const Duration(hours: 24)});

  /// How long a cached record stays fresh.
  final Duration ttl;

  /// Classifies a record last fetched at [cachedAtUtc].
  ///
  /// Null means the record was never fetched. Timestamps in the future
  /// (clock skew) are treated as fresh.
  CacheState classify(DateTime? cachedAtUtc, {DateTime? now}) {
    if (cachedAtUtc == null) return CacheState.missing;
    final reference = (now ?? DateTime.now()).toUtc();
    final age = reference.difference(cachedAtUtc.toUtc());
    return age <= ttl ? CacheState.fresh : CacheState.stale;
  }
}
