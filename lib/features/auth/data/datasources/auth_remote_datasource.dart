import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/auth/data/models/login_response_model.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/registration.dart';

abstract interface class AuthRemoteDataSource {
  Future<LoginResponseModel> login({
    required String identifier,
    required String password,
  });

  Future<void> register(Registration data);

  Future<String> getLegalVersion();

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<LoginResponseModel> login({
    required String identifier,
    required String password,
  }) async {
    // El backend llama `email` al campo aunque acepta correo o identificación.
    final body = await _client.post(
      'auth/login',
      data: {'email': identifier, 'password': password},
      requiresAuth: false,
    );
    return LoginResponseModel.fromJson(body);
  }

  @override
  Future<void> register(Registration data) => _client.post(
    'clientes',
    data: {
      'identificacion': data.identificacion,
      'nombres': data.nombres,
      'apellidos': data.apellidos,
      'correo_electronico': data.correo,
      'telefono': ?data.telefono,
      'tipo_cliente': data.tipoCliente?.label,
      'contrasenia': data.contrasenia,
      'acepta_terminos': data.aceptaTerminos,
      'version_legal': data.versionLegal,
    },
    requiresAuth: false,
  );

  @override
  Future<String> getLegalVersion() async {
    final data = await _client.get('legal', requiresAuth: false);
    if (data case {'version': final String version} when version.isNotEmpty) {
      return version;
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }

  @override
  Future<void> requestPasswordReset(String email) => _client.post(
    'auth/forgot-password',
    data: {'email': email},
    requiresAuth: false,
  );

  @override
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) => _client.post(
    'auth/reset-password',
    data: {'email': email, 'otp': otp, 'newPassword': newPassword},
    requiresAuth: false,
  );
}
