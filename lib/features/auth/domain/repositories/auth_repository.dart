import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/registration.dart';

abstract interface class AuthRepository {
  /// [identifier] es el correo o la identificación (RF-02).
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
  });

  /// Crea la cuenta de cliente (RF-01). Los datos ya vienen validados.
  Future<Result<void>> register(Registration data);

  /// Versión vigente de los términos y la política de datos.
  Future<Result<String>> getLegalVersion();

  /// Envía el código OTP al correo (RF-05). El servidor responde igual
  /// exista o no la cuenta.
  Future<Result<void>> requestPasswordReset(String email);

  /// Fija la nueva contraseña con el código recibido (RF-05).
  Future<Result<void>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });

  /// Este teléfono tiene activado el ingreso con huella o rostro.
  Future<bool> hasBiometricCredential();

  /// Activa el ingreso con huella en este teléfono (requiere sesión).
  Future<Result<void>> enableBiometric();

  /// Inicia sesión con la credencial del teléfono (la huella ya se verificó).
  /// Si el servidor la rechaza, se borra del teléfono.
  Future<Result<AuthSession>> loginWithBiometric();

  /// Desactiva el ingreso con huella en este teléfono: borra la credencial
  /// y la revoca en el servidor (si el servidor falla, igual se borra).
  Future<Result<void>> disableBiometric();

  /// En este teléfono se respondió "Ahora no" a activar la huella.
  Future<bool> isBiometricOfferDeclined();

  Future<void> setBiometricOfferDeclined(bool declined);
}
