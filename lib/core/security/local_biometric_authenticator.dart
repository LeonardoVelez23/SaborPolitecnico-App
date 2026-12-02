import 'package:local_auth/local_auth.dart';
import 'package:sabor_politecnico/core/security/biometric_authenticator.dart';

/// Huella o rostro con `local_auth` (BiometricPrompt en Android, Face ID /
/// Touch ID en iOS).
class LocalBiometricAuthenticator implements BiometricAuthenticator {
  LocalBiometricAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.canCheckBiometrics &&
          (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on Exception {
      return false;
    }
  }

  @override
  Future<bool> usesFace() async {
    try {
      return (await _auth.getAvailableBiometrics()).contains(
        BiometricType.face,
      );
    } on Exception {
      return false;
    }
  }

  @override
  Future<BiometricCheck> authenticate(String reason) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
      return ok ? BiometricCheck.success : BiometricCheck.failed;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout => BiometricCheck.cancelled,
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.noCredentialsSet => BiometricCheck.unavailable,
        _ => BiometricCheck.failed,
      };
    } on Exception {
      return BiometricCheck.failed;
    }
  }
}
