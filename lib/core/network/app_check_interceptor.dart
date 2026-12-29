import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sabor_politecnico/core/app_check/app_check_token_source.dart';

const String appCheckHeader = 'X-Firebase-AppCheck';

/// Añade el token de App Check a las peticiones que cambian datos (RNF-24).
///
/// Los `GET` no lo llevan: el backend no lo pide en ellos y así el catálogo
/// no espera a Play Integrity al abrir la app. Si el token tarda más de
/// [timeout] o no se obtiene, la petición sale sin él.
class AppCheckInterceptor extends Interceptor {
  AppCheckInterceptor(
    this._source, {
    this.timeout = const Duration(seconds: 8),
  });

  final AppCheckTokenSource _source;
  final Duration timeout;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.method.toUpperCase() != 'GET') {
      final token = await _token();
      if (token != null && token.isNotEmpty) {
        options.headers[appCheckHeader] = token;
      }
    }
    handler.next(options);
  }

  Future<String?> _token() async {
    try {
      return await _source.token().timeout(timeout);
    } on Object {
      return null;
    }
  }
}
