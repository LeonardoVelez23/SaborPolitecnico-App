import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';

abstract interface class AuthRepository {
  /// [identifier] es el correo o la identificación (RF-02).
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
  });
}
