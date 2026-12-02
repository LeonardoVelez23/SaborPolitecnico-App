import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/auth/data/models/login_response_model.dart';

/// Respuesta de `POST /auth/biometrico`: la del login más una `credencial`
/// nueva (la anterior deja de servir).
class BiometricLoginModel {
  const BiometricLoginModel({required this.login, required this.credential});

  factory BiometricLoginModel.fromJson(Object? json) {
    final credential = json is Map<String, dynamic> ? json['credencial'] : null;
    if (credential is! String || credential.isEmpty) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    return BiometricLoginModel(
      login: LoginResponseModel.fromJson(json),
      credential: credential,
    );
  }

  final LoginResponseModel login;
  final String credential;
}
