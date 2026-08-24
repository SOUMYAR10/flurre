/// Expresses preferred provider ordering for a given operation.
///
/// Preference is in-memory only for this phase. Persistence will be added
/// in a future settings phase when a UI exists to configure it.
///
/// A provider ID must not appear more than once across primary, secondary,
/// and fallback lists.
class ProviderPreference {
  const ProviderPreference({
    required this.primaryProviderId,
    this.secondaryProviderIds = const [],
    this.fallbackProviderIds = const [],
  });

  final String primaryProviderId;
  final List<String> secondaryProviderIds;
  final List<String> fallbackProviderIds;

  /// All provider IDs in priority order: primary → secondary → fallback.
  List<String> get orderedProviderIds => [
        primaryProviderId,
        ...secondaryProviderIds,
        ...fallbackProviderIds,
      ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProviderPreference &&
          primaryProviderId == other.primaryProviderId &&
          _listEquals(secondaryProviderIds, other.secondaryProviderIds) &&
          _listEquals(fallbackProviderIds, other.fallbackProviderIds);

  @override
  int get hashCode => Object.hash(
        primaryProviderId,
        Object.hashAll(secondaryProviderIds),
        Object.hashAll(fallbackProviderIds),
      );

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}