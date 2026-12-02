import 'package:sabor_politecnico/core/security/biometric_authenticator.dart';
import 'package:sabor_politecnico/core/session/session_controller.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/biometric_credential_storage.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/biometric_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/biometric_usecases.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';

/// Huella o rostro simulados: [available] y lo que responde el diálogo.
class FakeBiometricAuthenticator implements BiometricAuthenticator {
  FakeBiometricAuthenticator({
    this.available = true,
    this.result = BiometricCheck.success,
    this.face = false,
  });

  bool available;
  bool face;
  BiometricCheck result;
  final List<String> reasons = [];

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> usesFace() async => face;

  @override
  Future<BiometricCheck> authenticate(String reason) async {
    reasons.add(reason);
    return result;
  }
}

class FakeBiometricStorage implements BiometricCredentialStorage {
  FakeBiometricStorage([this.credential]);

  String? credential;
  bool declined = false;

  @override
  Future<String?> read() async => credential;

  @override
  Future<void> save(String credential) async => this.credential = credential;

  @override
  Future<void> clear() async => credential = null;

  @override
  Future<bool> readOfferDeclined() async => declined;

  @override
  Future<void> saveOfferDeclined(bool declined) async =>
      this.declined = declined;
}

/// LoginViewModel con el ingreso con huella desactivado (sin credencial).
LoginViewModel loginViewModelWithoutBiometric(
  LoginUseCase login,
  SessionController session,
  BiometricRepository repository,
) {
  final authenticator = FakeBiometricAuthenticator(available: false);
  return LoginViewModel(
    login,
    session,
    GetBiometricStatusUseCase(repository, authenticator),
    LoginWithBiometricUseCase(repository, authenticator),
  );
}
