import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user.dart';

/// Resultado de un inicio de sesión: JWT (válido 8 h) y usuario.
class AuthSession extends Equatable {
  const AuthSession({required this.token, required this.user});

  final String token;
  final User user;

  @override
  List<Object?> get props => [token, user];
}
