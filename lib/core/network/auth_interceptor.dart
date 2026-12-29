import 'package:dio/dio.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

/// Clave de `RequestOptions.extra` para marcar peticiones públicas.
const String requiresAuthKey = 'requiresAuth';

/// Añade `Authorization: Bearer <token>` y avisa cuando el servidor
/// responde 401 en una ruta protegida, para cerrar la sesión (RF-04).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.tokenStorage, required this.onUnauthorized});

  final TokenStorage tokenStorage;
  final void Function() onUnauthorized;

  bool _requiresAuth(RequestOptions options) =>
      options.extra[requiresAuthKey] != false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_requiresAuth(options)) {
      final token = await tokenStorage.read();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401 &&
        _requiresAuth(err.requestOptions) &&
        !_keepsSession(err.response?.data)) {
      onUnauthorized();
    }
    handler.next(err);
  }

  /// `reautenticacion_requerida` (desvincular Google o eliminar la cuenta
  /// sin contraseña, RN-33) y `app_check` (el servidor no pudo comprobar la
  /// app, RN-36): la sesión sigue vigente.
  static const _sessionKeepingCodes = {
    'reautenticacion_requerida',
    'app_check',
  };

  static bool _keepsSession(Object? body) =>
      body is Map && _sessionKeepingCodes.contains(body['codigo']);
}
