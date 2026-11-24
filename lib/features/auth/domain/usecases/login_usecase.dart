import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

/// Inicia sesión con correo o identificación y contraseña (RF-02).
///
/// Entran clientes y personal (RF-54): el router lleva a cada uno a sus
/// pantallas según el rol.
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSession>> call({
    required String identifier,
    required String password,
  }) async {
    final cleanIdentifier = identifier.trim();
    if (cleanIdentifier.isEmpty || password.isEmpty) {
      return Failed(ValidationFailure(MessageCode.enterLoginCredentials));
    }

    return _repository.login(identifier: cleanIdentifier, password: password);
  }
}
