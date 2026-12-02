import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

/// Pide el código de recuperación de contraseña (RF-05).
class RequestPasswordResetUseCase {
  const RequestPasswordResetUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call(String email) async {
    final clean = email.trim().toLowerCase();
    if (Validators.email(clean) case final error?) {
      return Failed(ValidationFailure(error));
    }
    return _repository.requestPasswordReset(clean);
  }
}
