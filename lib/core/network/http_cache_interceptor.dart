import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:sabor_politecnico/core/network/cache_policy.dart';
import 'package:sabor_politecnico/core/network/http_cache_store.dart';

/// Clave en `Response.extra`: `true` cuando no hubo conexión y se devolvió
/// una respuesta guardada sin revalidar con el servidor.
const String fromOfflineCacheKey = 'fromOfflineCache';

const String _cacheKeyExtra = '_httpCacheKey';
const String _cacheEntryExtra = '_httpCacheEntry';

/// Clave canónica de caché para un `GET`: origen + ruta + parámetros ordenados.
String httpCacheKeyFor(Uri uri) {
  final path = uri.path.endsWith('/') && uri.path.length > 1
      ? uri.path.substring(0, uri.path.length - 1)
      : uri.path;
  final entries = uri.queryParametersAll.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  final query = <String>[];
  for (final entry in entries) {
    final values = [...entry.value]..sort();
    for (final value in values) {
      query.add(
        '${Uri.encodeQueryComponent(entry.key)}='
        '${Uri.encodeQueryComponent(value)}',
      );
    }
  }
  final origin = uri.hasAuthority ? '${uri.scheme}://${uri.authority}' : '';
  return query.isEmpty
      ? 'GET $origin$path'
      : 'GET $origin$path?${query.join('&')}';
}

/// Interceptor de Dio para caché HTTP con revalidación `ETag` / `If-None-Match`.
///
/// - En rutas permitidas por [_policy] envía `If-None-Match` con el `ETag`
///   guardado.
/// - Ante un `304 Not Modified` devuelve el cuerpo guardado como `200` (ya
///   revalidado: `fromOfflineCache` es `false`).
/// - Ante un fallo de red devuelve el cuerpo guardado marcado con
///   `fromOfflineCache: true`, para que la UI pueda mostrarlo en modo solo
///   lectura sin permitir pedir con precios sin revalidar.
/// - Respeta `Cache-Control: no-store`: nunca guarda respuestas con esa
///   directiva.
class HttpCacheInterceptor extends Interceptor {
  HttpCacheInterceptor(this._store, this._policy);

  final HttpCacheStore _store;
  final CachePolicy _policy;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_policy.isCacheable(options)) {
      handler.next(options);
      return;
    }
    final key = httpCacheKeyFor(options.uri);
    options.extra[_cacheKeyExtra] = key;
    final cached = await _store.read(key);
    if (cached != null) {
      options.extra[_cacheEntryExtra] = cached;
      final etag = cached.etag;
      if (etag != null &&
          etag.isNotEmpty &&
          !options.headers.containsKey('If-None-Match')) {
        options.headers['If-None-Match'] = etag;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final key = response.requestOptions.extra[_cacheKeyExtra] as String?;
    if (key == null) {
      handler.next(response);
      return;
    }
    final cacheControl = response.headers.value(HttpHeaders.cacheControlHeader);
    if (_hasNoStore(cacheControl)) {
      unawaited(_store.delete(key));
      handler.next(response);
      return;
    }
    if (response.statusCode == HttpStatus.notModified) {
      final cached =
          response.requestOptions.extra[_cacheEntryExtra] as HttpCacheEntry? ??
          await _store.read(key);
      if (cached != null) {
        final updatedEtag = response.headers.value(HttpHeaders.etagHeader);
        if (updatedEtag != null &&
            updatedEtag.isNotEmpty &&
            updatedEtag != cached.etag) {
          await _store.write(
            key,
            HttpCacheEntry(body: cached.body, etag: updatedEtag),
          );
        }
        handler.resolve(
          Response<dynamic>(
            requestOptions: response.requestOptions,
            statusCode: HttpStatus.ok,
            data: cached.body,
            headers: response.headers,
            extra: {
              ...response.requestOptions.extra,
              fromOfflineCacheKey: false,
            },
          ),
        );
        return;
      }
    }
    if (response.statusCode == HttpStatus.ok && response.data != null) {
      final etag = response.headers.value(HttpHeaders.etagHeader);
      await _store.write(key, HttpCacheEntry(body: response.data, etag: etag));
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final key = err.requestOptions.extra[_cacheKeyExtra] as String?;
    if (key == null) {
      handler.next(err);
      return;
    }
    final cached =
        err.requestOptions.extra[_cacheEntryExtra] as HttpCacheEntry? ??
        await _store.read(key);
    if (cached == null) {
      handler.next(err);
      return;
    }

    if (err.type == DioExceptionType.badResponse &&
        err.response?.statusCode == HttpStatus.notModified) {
      final headers = err.response?.headers ?? Headers();
      final updatedEtag = headers.value(HttpHeaders.etagHeader);
      if (updatedEtag != null &&
          updatedEtag.isNotEmpty &&
          updatedEtag != cached.etag) {
        await _store.write(
          key,
          HttpCacheEntry(body: cached.body, etag: updatedEtag),
        );
      }
      handler.resolve(
        Response<dynamic>(
          requestOptions: err.requestOptions,
          statusCode: HttpStatus.ok,
          data: cached.body,
          headers: headers,
          extra: {...err.requestOptions.extra, fromOfflineCacheKey: false},
        ),
      );
      return;
    }

    if (_isNetworkError(err)) {
      handler.resolve(
        Response<dynamic>(
          requestOptions: err.requestOptions,
          statusCode: HttpStatus.ok,
          data: cached.body,
          extra: {...err.requestOptions.extra, fromOfflineCacheKey: true},
        ),
      );
      return;
    }

    handler.next(err);
  }

  static bool _hasNoStore(String? header) {
    if (header == null || header.isEmpty) return false;
    return header
        .split(',')
        .any((directive) => directive.trim().toLowerCase() == 'no-store');
  }

  static bool _isNetworkError(DioException err) => switch (err.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout ||
    DioExceptionType.connectionError => true,
    DioExceptionType.unknown => err.error is SocketException,
    _ => false,
  };
}
