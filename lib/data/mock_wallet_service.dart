import '../domain/wallet_service.dart';

/// Brief rules: any 6-digit code is accepted except 000000.
/// [notEligible] is the debug switch for the "card not eligible" failure.
class MockWalletProvisioningService implements WalletProvisioningService {
  MockWalletProvisioningService({required this.notEligible});

  final bool Function() notEligible;

  @override
  Future<bool> verifyCode(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return code != '000000';
  }

  @override
  Future<void> provision() async {
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (notEligible()) throw const WalletNotEligibleException();
  }
}
