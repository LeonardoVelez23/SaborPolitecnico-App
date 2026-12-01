import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/auth/data/models/login_response_model.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';

/// Respuesta de `POST auth/social`: la sesión, o qué falta para entrar.
sealed class SocialLoginResponse {
  const SocialLoginResponse();
}

final class SocialLoginSession extends SocialLoginResponse {
  const SocialLoginSession(this.login);

  final LoginResponseModel login;
}

/// 409 `completar_registro` con `data {nombres, apellidos, correo}`.
final class SocialLoginRegister extends SocialLoginResponse {
  const SocialLoginRegister({
    this.nombres = '',
    this.apellidos = '',
    this.correo = '',
  });

  final String nombres;
  final String apellidos;
  final String correo;
}

/// 409 `vincular_cuenta` con `data {correo}`.
final class SocialLoginLink extends SocialLoginResponse {
  const SocialLoginLink(this.correo);

  final String correo;
}

/// Rutas `auth/social*` del backend (DERCAS 13: ingreso con Google o Apple).
abstract interface class SocialAuthRemoteDataSource {
  Future<SocialLoginResponse> login(String idToken);

  Future<LoginResponseModel> register(String idToken, SocialRegistration data);

  Future<LoginResponseModel> link(String idToken, String password);

  /// Proveedores vinculados y `clave_propia`, de `GET perfil` (con sesión).
  Future<LinkedProviders> linkedProviders();

  /// `DELETE auth/social/:proveedor`; [idToken] reciente si la cuenta no
  /// tiene contraseña (RN-33).
  Future<void> unlink(SocialProvider provider, {String? idToken});
}

class SocialAuthRemoteDataSourceImpl implements SocialAuthRemoteDataSource {
  const SocialAuthRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  static const _register = 'completar_registro';
  static const _link = 'vincular_cuenta';

  @override
  Future<SocialLoginResponse> login(String idToken) async {
    try {
      final body = await _client.post(
        'auth/social',
        data: {'id_token': idToken},
        requiresAuth: false,
      );
      return SocialLoginSession(LoginResponseModel.fromJson(body));
    } on ServerException catch (e) {
      final data = e.details ?? const <String, dynamic>{};
      switch (e.apiCode) {
        case _register:
          return SocialLoginRegister(
            nombres: _text(data['nombres']),
            apellidos: _text(data['apellidos']),
            correo: _text(data['correo']),
          );
        case _link:
          return SocialLoginLink(_text(data['correo']));
      }
      rethrow;
    }
  }

  @override
  Future<LoginResponseModel> register(
    String idToken,
    SocialRegistration data,
  ) async {
    final body = await _client.post(
      'auth/social/registro',
      data: {
        'id_token': idToken,
        'identificacion': data.identificacion,
        'nombres': data.nombres,
        'apellidos': data.apellidos,
        'telefono': ?data.telefono,
        'acepta_terminos': data.aceptaTerminos,
        'version_legal': data.versionLegal,
      },
      requiresAuth: false,
    );
    return LoginResponseModel.fromJson(body);
  }

  @override
  Future<LoginResponseModel> link(String idToken, String password) async {
    final body = await _client.post(
      'auth/social/vincular',
      data: {'id_token': idToken, 'contrasenia': password},
      requiresAuth: false,
    );
    return LoginResponseModel.fromJson(body);
  }

  @override
  Future<LinkedProviders> linkedProviders() async {
    // El backend no tiene `GET auth/social`: los proveedores y si la cuenta
    // tiene contraseña propia llegan en `GET perfil` (openapi.js).
    final data = await _client.get('perfil');
    return linkedProvidersFromJson(data);
  }

  @override
  Future<void> unlink(SocialProvider provider, {String? idToken}) =>
      _client.delete(
        'auth/social/${provider.api}',
        data: idToken == null ? null : {'id_token': idToken},
      );

  /// Lee `GET perfil`: `proveedores_vinculados: [{proveedor, correo,
  /// vinculado_en}]` y `clave_propia` (false si se creó con Google y aún no
  /// fijó una contraseña, RN-33). También acepta `proveedores` (lo que
  /// devuelve `DELETE auth/social/:proveedor`).
  static LinkedProviders linkedProvidersFromJson(Object? data) {
    final list = switch (data) {
      {'proveedores_vinculados': final List<dynamic> l} => l,
      {'proveedores': final List<dynamic> l} => l,
      Map() => const <dynamic>[],
      final List<dynamic> l => l,
      _ => throw const ServerException.of(MessageCode.unexpectedResponse),
    };
    final providers = <SocialProvider>{
      for (final item in list)
        ?SocialProvider.fromApi(item is Map ? item['proveedor'] : item),
    };
    final hasPassword = switch (data) {
      {'clave_propia': final bool v} => v,
      // Sin el dato, se asume que sí: el servidor rechaza si no (RN-33).
      _ => true,
    };
    return LinkedProviders(providers: providers, hasPassword: hasPassword);
  }

  static String _text(Object? value) => value is String ? value.trim() : '';
}
