import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

/// Inicia sesión con correo o identificación y contraseña (RF-02).
///
/// La app móvil es para clientes: el personal del restaurante usa el
/// panel web, así que una cuenta de empleado se rechaza.
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  static const staffNotAllowedMessage =
      'Esta app es para clientes. El personal del restaurante debe usar '
      'el panel web.';

  Future<Result<AuthSession>> call({
    required String identifier,
    required String password,
  }) async {
    final cleanIdentifier = identifier.trim();
    if (cleanIdentifier.isEmpty || password.isEmpty) {
      return const Failed(
        ValidationFailure(
          'Ingresa tu correo o identificación y tu contraseña.',
        ),
      );
    }

    final result = await _repository.login(
      identifier: cleanIdentifier,
      password: password,
    );

    if (result case Success(
      :final value,
    ) when value.user.rol != UserRole.cliente) {
      return const Failed(ForbiddenFailure(staffNotAllowedMessage));
    }
    return result;
  }
}
