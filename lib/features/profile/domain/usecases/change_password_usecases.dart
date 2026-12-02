import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/profile_repository.dart';

/// Envía el código para cambiar la contraseña al correo de la cuenta.
class RequestPasswordCodeUseCase {
  const RequestPasswordCodeUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Result<void>> call(String correo) =>
      _repository.requestPasswordCode(correo.trim().toLowerCase());
}

/// Cambia la contraseña con el código del correo (RF-06).
class ChangePasswordUseCase {
  const ChangePasswordUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Result<void>> call({
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final error =
        Validators.otp(otp) ??
        Validators.password(newPassword) ??
        Validators.confirmPassword(confirmPassword, newPassword);
    if (error != null) return Failed(ValidationFailure(error));
    return _repository.changePassword(
      otp: otp.trim(),
      newPassword: newPassword,
    );
  }
}
