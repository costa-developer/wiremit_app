/// Thrown when the card cannot be added to a wallet.
class WalletNotEligibleException implements Exception {
  const WalletNotEligibleException();
}

/// Adding a card to Apple Pay or Google Pay. The real integration is out of
/// scope, so the app only ever talks to this interface.
abstract interface class WalletProvisioningService {
  /// True when the one-time code is accepted.
  Future<bool> verifyCode(String code);

  /// Adds the card to the wallet. Throws [WalletNotEligibleException].
  Future<void> provision();
}
