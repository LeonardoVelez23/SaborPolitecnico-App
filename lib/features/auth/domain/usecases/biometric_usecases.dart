import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/security/biometric_authenticator.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/biometric_repository.dart';

/// Si el teléfono puede usar huella o rostro y si ya está activado.
class BiometricStatus {
  const BiometricStatus({
    required this.available,
    required this.enabled,
    this.face = false,
  });

  final bool available;
  final bool enabled;

  /// Usa el rostro (Face ID) en vez de la huella.
  final bool face;
}

class GetBiometricStatusUseCase {
  const GetBiometricStatusUseCase(this._repository, this._authenticator);

  final BiometricRepository _repository;
  final BiometricAuthenticator _authenticator;

  Future<BiometricStatus> call() async => BiometricStatus(
    available: await _authenticator.isAvailable(),
    enabled: await _repository.hasBiometricCredential(),
    face: await _authenticator.usesFace(),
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

  final BiometricRepository _repository;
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

/// Activa el ingreso con huella en este teléfono. Primero se pide la
/// huella (confirma que es el dueño del teléfono).
class EnableBiometricLoginUseCase {
  const EnableBiometricLoginUseCase(this._repository, this._authenticator);

  final BiometricRepository _repository;
  final BiometricAuthenticator _authenticator;

  /// [reason] es el texto del diálogo del sistema, ya traducido.
  Future<Result<void>> call({required String reason}) async {
    if (_checkFailure(await _authenticator.authenticate(reason))
        case final failure?) {
      return Failed(failure);
    }
    final result = await _repository.enableBiometric();
    if (result is Success) await _repository.setBiometricOfferDeclined(false);
    return result;
  }
}

/// Tras ingresar con contraseña, si conviene ofrecer activar la huella:
/// el teléfono la tiene, aún no hay una cuenta con la huella activada en
/// este teléfono y no se respondió "Ahora no" antes. Solo para clientes.
class ShouldOfferBiometricUseCase {
  const ShouldOfferBiometricUseCase(this._repository, this._authenticator);

  final BiometricRepository _repository;
  final BiometricAuthenticator _authenticator;

  Future<bool> call() async {
    if (await _repository.hasBiometricCredential()) return false;
    if (await _repository.isBiometricOfferDeclined()) return false;
    return _authenticator.isAvailable();
  }
}

/// "Ahora no": no se vuelve a ofrecer en este teléfono (hasta restablecer).
class DeclineBiometricOfferUseCase {
  const DeclineBiometricOfferUseCase(this._repository);

  final BiometricRepository _repository;

  Future<void> call() => _repository.setBiometricOfferDeclined(true);
}

/// Perfil → Restablecer huella o rostro: quita la credencial del teléfono
/// (y la revoca en el servidor si es de esta cuenta) y olvida el "Ahora
/// no", así la próxima cuenta que ingrese con contraseña puede activarla.
class ResetBiometricUseCase {
  const ResetBiometricUseCase(this._repository);

  final BiometricRepository _repository;

  Future<Result<void>> call() async {
    final result = await _repository.disableBiometric();
    await _repository.setBiometricOfferDeclined(false);
    return result;
  }
}
