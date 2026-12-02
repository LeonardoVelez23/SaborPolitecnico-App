import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/auth/data/models/biometric_login_model.dart';

abstract interface class BiometricRemoteDataSource {
  /// Activa el ingreso con huella en este dispositivo (con sesión).
  /// Devuelve la credencial que se guarda en el teléfono.
  Future<String> enableBiometric({required String device});

  /// Ingresa con la credencial; el servidor entrega una credencial nueva.
  Future<BiometricLoginModel> loginWithBiometric(String credential);

  Future<void> disableBiometric(String credential);
}

class BiometricRemoteDataSourceImpl implements BiometricRemoteDataSource {
  const BiometricRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<String> enableBiometric({required String device}) async {
    final data = await _client.post(
      'auth/biometrico/activar',
      data: {'dispositivo': device},
    );
    if (data case {
      'credencial': final String credential,
    } when credential.isNotEmpty) {
      return credential;
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }

  @override
  Future<BiometricLoginModel> loginWithBiometric(String credential) async {
    final body = await _client.post(
      'auth/biometrico',
      data: {'credencial': credential},
      requiresAuth: false,
    );
    return BiometricLoginModel.fromJson(body);
  }

  @override
  Future<void> disableBiometric(String credential) =>
      _client.delete('auth/biometrico', data: {'credencial': credential});
}
