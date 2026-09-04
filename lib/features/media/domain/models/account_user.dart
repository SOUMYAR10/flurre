/// Minimal representation of a user authenticated with an external provider.
///
/// This is a domain-layer value object — it contains no credentials and
/// no authentication state.
class AccountUser {
  const AccountUser({
    required this.providerId,
    required this.userId,
    required this.displayName,
    this.avatarUrl,
  });

  /// The [ProviderIdentity.providerId] of the provider that owns this account.
  final String providerId;

  /// The user's stable identifier on the external service.
  final String userId;

  final String displayName;

  /// Optional avatar URL. May be null when not provided by the service.
  final String? avatarUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccountUser &&
          providerId == other.providerId &&
          userId == other.userId;

  @override
  int get hashCode => Object.hash(providerId, userId);
}
