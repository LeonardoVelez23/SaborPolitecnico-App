import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:sabor_politecnico/core/app_check/app_check_token_source.dart';
import 'package:sabor_politecnico/core/constants/api_constants.dart';
import 'package:sabor_politecnico/core/network/app_check_interceptor.dart';
import 'package:sabor_politecnico/core/network/auth_interceptor.dart';
import 'package:sabor_politecnico/core/network/cache_policy.dart';
import 'package:sabor_politecnico/core/network/http_cache_interceptor.dart';
import 'package:sabor_politecnico/core/network/http_cache_store.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

Dio createDio({
  required TokenStorage tokenStorage,
  required void Function() onUnauthorized,
  HttpCacheStore? cacheStore,
  CachePolicy? cachePolicy,
  AppCheckTokenSource appCheck = const NoopAppCheckTokenSource(),
  String? baseUrl,
}) {
  final url = baseUrl ?? ApiConstants.baseUrl;
  final dio = Dio(
    BaseOptions(
      // Dio concatena baseUrl + ruta: sin la barra final quedaría `v1productos`.
      baseUrl: url.endsWith('/') ? url : '$url/',
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      contentType: Headers.jsonContentType,
      headers: {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(tokenStorage: tokenStorage, onUnauthorized: onUnauthorized),
  );

  dio.interceptors.add(AppCheckInterceptor(appCheck));

  if (cacheStore != null && cachePolicy != null) {
    dio.interceptors.add(HttpCacheInterceptor(cacheStore, cachePolicy));
  }

  if (kDebugMode) {
    // Sin cabeceras ni cuerpos: evita imprimir tokens y contraseñas.
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        responseHeader: false,
        logPrint: (line) => debugPrint(line.toString()),
      ),
    );
  }

  return dio;
}
