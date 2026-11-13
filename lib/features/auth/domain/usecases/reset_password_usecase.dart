import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

/// Fija una contraseña nueva con el código OTP del correo (RF-05).
class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call({
    required String email,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final error =
        Validators.otp(otp) ??
        Validators.password(newPassword) ??
        Validators.confirmPassword(confirmPassword, newPassword);
    if (error != null) return Failed(ValidationFailure(error));

    return _repository.resetPassword(
      email: email.trim().toLowerCase(),
      otp: otp.trim(),
      newPassword: newPassword,
    );
  }
}
