import 'dart:io';

import 'package:dio/dio.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/auth_interceptor.dart';
import 'package:sabor_politecnico/core/network/http_cache_interceptor.dart';
import 'package:sabor_politecnico/core/network/http_cache_store.dart';

/// Respuesta de [ApiClient.getWithMeta] con información de caché.
class ApiResponse {
  const ApiResponse({required this.data, this.fromOfflineCache = false});

  final dynamic data;

  /// `true` cuando no hubo conexión y el cuerpo provino de la caché sin
  /// revalidar con el servidor.
  final bool fromOfflineCache;
}

/// Cliente HTTP de `logrod_backend`.
///
/// El backend responde `{success, message, data}`. Este cliente devuelve
/// solo `data` (o el cuerpo completo si no trae `data`) y convierte cualquier error en una [AppException].
/// Las rutas van relativas a `/api/v1` (p. ej. `productos`, `auth/login`).
class ApiClient {
  ApiClient(this._dio, {this.cacheStore});

  final Dio _dio;
  final HttpCacheStore? cacheStore;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) async => (await getWithMeta(
    path,
    queryParameters: queryParameters,
    requiresAuth: requiresAuth,
  )).data;

  Future<ApiResponse> getWithMeta(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) async {
    final response = await _sendResponse(
      () => _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: _options(requiresAuth),
      ),
    );
    return ApiResponse(
      data: _unwrap(response.data),
      fromOfflineCache: response.extra[fromOfflineCacheKey] == true,
    );
  }

  /// Lee el último cuerpo guardado en la caché HTTP para un `GET`, sin red.
  /// Devuelve `null` si no hay caché configurada o no existe la entrada.
  Future<dynamic> readCached(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final store = cacheStore;
    if (store == null) return null;
    final options = RequestOptions(
      path: path,
      baseUrl: _dio.options.baseUrl,
      queryParameters: queryParameters,
      method: 'GET',
    );
    final entry = await store.read(httpCacheKeyFor(options.uri));
    if (entry == null) return null;
    try {
      return _unwrap(entry.body);
    } on AppException {
      return null;
    }
  }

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

  Future<dynamic> patch(
    String path, {
    Object? data,
    bool requiresAuth = true,
  }) => _send(
    () =>
        _dio.patch<dynamic>(path, data: data, options: _options(requiresAuth)),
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
    final response = await _sendResponse(request);
    return _unwrap(response.data);
  }

  Future<Response<dynamic>> _sendResponse(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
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
