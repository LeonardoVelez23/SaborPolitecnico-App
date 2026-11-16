import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/security/biometric_authenticator.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

/// Si el teléfono puede usar huella o rostro y si ya está activado.
class BiometricStatus {
  const BiometricStatus({required this.available, required this.enabled});

  final bool available;
  final bool enabled;
}

class GetBiometricStatusUseCase {
  const GetBiometricStatusUseCase(this._repository, this._authenticator);

  final AuthRepository _repository;
  final BiometricAuthenticator _authenticator;

  Future<BiometricStatus> call() async => BiometricStatus(
    available: await _authenticator.isAvailable(),
    enabled: await _repository.hasBiometricCredential(),
  );
}

Failure? _checkFailure(BiometricCheck check) => switch (check) {
  BiometricCheck.success => null,
  BiometricCheck.cancelled => AppFailure(MessageCode.biometricCancelled),
  BiometricCheck.unavailable => AppFailure(MessageCode.biometricUnavailable),
  BiometricCheck.failed => AppFailure(MessageCode.biometricFailed),
};

/// Inicia sesión con la huella o el rostro: primero el teléfono verifica
/// a la persona y solo entonces se usa la credencial guardada.
class LoginWithBiometricUseCase {
  const LoginWithBiometricUseCase(this._repository, this._authenticator);

  final AuthRepository _repository;
  final BiometricAuthenticator _authenticator;

  /// [reason] es el texto del diálogo del sistema, ya traducido.
  Future<Result<AuthSession>> call({required String reason}) async {
    if (_checkFailure(await _authenticator.authenticate(reason))
        case final failure?) {
      return Failed(failure);
    }
    final result = await _repository.loginWithBiometric();
    if (result case Success(
      :final value,
    ) when value.user.rol != UserRole.cliente) {
      return Failed(ForbiddenFailure(MessageCode.staffNotAllowed));
    }
    return result;
  }
}

/// Activa o desactiva el ingreso con huella en este teléfono. Para
/// activarlo se pide la huella (confirma que es el dueño del teléfono).
class SetBiometricLoginUseCase {
  const SetBiometricLoginUseCase(this._repository, this._authenticator);

  final AuthRepository _repository;
  final BiometricAuthenticator _authenticator;

  Future<Result<void>> call({
    required bool enabled,
    required String reason,
  }) async {
    if (!enabled) return _repository.disableBiometric();
    if (_checkFailure(await _authenticator.authenticate(reason))
        case final failure?) {
      return Failed(failure);
    }
    return _repository.enableBiometric();
  }
}
