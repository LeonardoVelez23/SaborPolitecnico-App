import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/auth/data/models/user_model.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';

/// Respuesta de `POST /auth/login`: `{success, message, token, user}`.
class LoginResponseModel {
  const LoginResponseModel({required this.token, required this.user});

  factory LoginResponseModel.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) throw _invalid;
    final token = json['token'];
    final user = json['user'];
    if (token is! String || token.isEmpty || user is! Map<String, dynamic>) {
      throw _invalid;
    }
    return LoginResponseModel(token: token, user: UserModel.fromJson(user));
  }

  final String token;
  final UserModel user;

  AuthSession toEntity() => AuthSession(token: token, user: user.toEntity());

  static const _invalid = ServerException.of(MessageCode.unexpectedResponse);
}
