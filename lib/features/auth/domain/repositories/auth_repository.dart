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
}
