import 'dart:io';

import 'package:dio/dio.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/auth_interceptor.dart';

/// Cliente HTTP de `logrod_backend`.
///
/// El backend responde `{success, message, data}`. Este cliente devuelve
/// solo `data` (o el cuerpo completo si no trae `data`) y convierte cualquier error en una [AppException].
/// Las rutas van relativas a `/api/v1` (p. ej. `productos`, `auth/login`).
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) => _send(
    () => _dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
      options: _options(requiresAuth),
    ),
  );

  Future<dynamic> post(String path, {Object? data, bool requiresAuth = true}) =>
      _send(
        () => _dio.post<dynamic>(
          path,
          data: data,
          options: _options(requiresAuth),
        ),
      );

  Future<dynamic> put(String path, {Object? data, bool requiresAuth = true}) =>
      _send(
        () => _dio.put<dynamic>(
          path,
          data: data,
          options: _options(requiresAuth),
        ),
      );

  Future<dynamic> delete(
    String path, {
    Object? data,
    bool requiresAuth = true,
  }) => _send(
    () =>
        _dio.delete<dynamic>(path, data: data, options: _options(requiresAuth)),
  );

  Options _options(bool requiresAuth) =>
      Options(extra: {requiresAuthKey: requiresAuth});

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    final Response<dynamic> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
    return _unwrap(response.data);
  }

  dynamic _unwrap(dynamic body) {
    if (body is Map<String, dynamic> && body.containsKey('success')) {
      if (body['success'] == false) {
        throw _serverError(_messageOf(body));
      }
      // Algunos endpoints (p. ej. auth/login) responden sin `data`:
      // `{success, message, token, user}`. En ese caso se devuelve todo.
      return body.containsKey('data') ? body['data'] : body;
    }
    return body;
  }

  AppException _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final message = _messageOf(e.response?.data);
        final body = e.response?.data;
        final apiCode = body is Map && body['codigo'] is String
            ? body['codigo'] as String
            : null;
        // Un 401 con `codigo` no es la sesión vencida sino un paso que falta
        // (p. ej. `reautenticacion_requerida`): se responde como los demás.
        if (status == 401 && apiCode == null) {
          return message == null
              ? const UnauthorizedException()
              : UnauthorizedException(message);
        }
        if (apiCode != null) {
          final details = body is Map && body['data'] is Map
              ? Map<String, dynamic>.from(body['data'] as Map)
              : null;
          return ServerException(
            message ?? '',
            statusCode: status,
            code: message == null ? MessageCode.unexpected : null,
            apiCode: apiCode,
            details: details,
          );
        }
        return _serverError(message, statusCode: status);
      case DioExceptionType.unknown:
        if (e.error is SocketException) return const NetworkException();
        return const ServerException.of(MessageCode.unexpected);
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
        return const ServerException.of(MessageCode.unexpected);
    }
  }

  String? _messageOf(dynamic body) {
    if (body is Map && body['message'] is String) {
      final message = (body['message'] as String).trim();
      if (message.isNotEmpty) return message;
    }
    return null;
  }

  /// Error con el mensaje del servidor o, si no trae, el genérico de la app.
  static ServerException _serverError(String? message, {int? statusCode}) =>
      message == null
      ? ServerException.of(MessageCode.unexpected, statusCode: statusCode)
      : ServerException(message, statusCode: statusCode);
}
