import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

enum AuthResult {
  /// The user proved who they are.
  success,

  /// The user cancelled or the check failed.
  failed,

  /// The device has no screen lock or biometrics set up.
  unavailable,
}

/// Asks the device to confirm the user: fingerprint, face or the device
/// passcode. Screens depend on this interface, so tests can fake it.
abstract interface class DeviceAuthService {
  Future<AuthResult> authenticate({required String reason});
}

class LocalDeviceAuthService implements DeviceAuthService {
  LocalDeviceAuthService([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<AuthResult> authenticate({required String reason}) async {
    try {
      if (!await _auth.isDeviceSupported()) return AuthResult.unavailable;
      final ok = await _auth.authenticate(localizedReason: reason);
      return ok ? AuthResult.success : AuthResult.failed;
    } on Exception {
      return AuthResult.failed;
    }
  }
}

final deviceAuthServiceProvider = Provider<DeviceAuthService>(
  (ref) => LocalDeviceAuthService(),
);
