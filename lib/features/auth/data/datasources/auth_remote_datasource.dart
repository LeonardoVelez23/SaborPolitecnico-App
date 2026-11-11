import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/auth/data/models/login_response_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<LoginResponseModel> login({
    required String identifier,
    required String password,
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
}
