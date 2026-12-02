import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/network/cache_policy.dart';
import 'package:sabor_politecnico/core/network/http_cache_interceptor.dart';
import 'package:sabor_politecnico/core/network/http_cache_store.dart';

class _ScriptedResponse {
  const _ScriptedResponse({
    this.statusCode = 200,
    this.body,
    this.headers = const {},
    this.error,
  });

  final int statusCode;
  final Object? body;
  final Map<String, List<String>> headers;
  final Object? error;
}

/// Adaptador HTTP que ejecuta respuestas en secuencia y registra las peticiones.
class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this._responses);

  final List<_ScriptedResponse> _responses;
  final List<RequestOptions> requests = [];
  int _index = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final next =
        _responses[_index < _responses.length
            ? _index++
            : _responses.length - 1];
    if (next.error != null) throw next.error!;
    final text = next.body == null ? '' : jsonEncode(next.body);
    return ResponseBody.fromString(
      text,
      next.statusCode,
      headers: {
        if (next.body != null)
          Headers.contentTypeHeader: [Headers.jsonContentType],
        ...next.headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _cachedClient(HttpClientAdapter adapter, HttpCacheStore store) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
    ..httpClientAdapter = adapter
    ..interceptors.add(HttpCacheInterceptor(store, publicCatalogCachePolicy()));
  return ApiClient(dio, cacheStore: store);
}

void main() {
  group('CachePolicy', () {
    final policy = publicCatalogCachePolicy();

    RequestOptions req(String method, String path) => RequestOptions(
      method: method,
      baseUrl: 'https://api.test/api/v1/',
      path: path,
    );

    test('permite solo los GET públicos del catálogo y textos legales', () {
      for (final path in [
        'legal',
        'legal/terminos',
        'legal/privacidad',
        'sucursales',
        'sucursales/1',
        'categorias',
        'categorias/2',
        'productos',
        'productos/42',
      ]) {
        expect(policy.isCacheable(req('GET', path)), isTrue, reason: path);
      }
    });

    test('rechaza rutas privadas, de gestión y métodos que no sean GET', () {
      for (final path in [
        'sucursales/gestion',
        'pedidos/mios',
        'perfil',
        'carrito',
        'pagos/mios',
        'clientes',
      ]) {
        expect(policy.isCacheable(req('GET', path)), isFalse, reason: path);
      }
      expect(policy.isCacheable(req('POST', 'productos')), isFalse);
      expect(policy.isCacheable(req('PUT', 'productos/1')), isFalse);
      expect(policy.isCacheable(req('DELETE', 'productos/1')), isFalse);
    });
  });

  group('FileHttpCacheStore', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('saborhub_cache_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('persiste cuerpo y ETag en disco entre instancias', () async {
      final store1 = FileHttpCacheStore(() async => tempDir);
      await store1.write(
        'GET https://api.test/api/v1/productos?sucursal_id=1',
        const HttpCacheEntry(
          etag: 'W/"abc-1"',
          body: {
            'success': true,
            'data': [
              {'id': 1},
            ],
          },
        ),
      );

      final store2 = FileHttpCacheStore(() async => tempDir);
      final entry = await store2.read(
        'GET https://api.test/api/v1/productos?sucursal_id=1',
      );
      expect(entry, isNotNull);
      expect(entry!.etag, 'W/"abc-1"');
      expect(entry.body, {
        'success': true,
        'data': [
          {'id': 1},
        ],
      });

      await store2.delete(
        'GET https://api.test/api/v1/productos?sucursal_id=1',
      );
      final store3 = FileHttpCacheStore(() async => tempDir);
      expect(
        await store3.read(
          'GET https://api.test/api/v1/productos?sucursal_id=1',
        ),
        isNull,
      );
    });

    test('un archivo corrupto en disco devuelve null sin fallar', () async {
      final cacheDir = Directory('${tempDir.path}/http_cache');
      await cacheDir.create(recursive: true);
      final store = FileHttpCacheStore(() async => tempDir);
      await store.write('key-1', const HttpCacheEntry(body: {'ok': true}));
      for (final file in cacheDir.listSync().whereType<File>()) {
        await file.writeAsString('{no-es-json');
      }

      final freshStore = FileHttpCacheStore(() async => tempDir);
      expect(await freshStore.read('key-1'), isNull);
    });
  });

  group('HttpCacheInterceptor', () {
    test(
      'guarda ETag, envía If-None-Match y ante 304 usa el cuerpo guardado',
      () async {
        final store = MemoryHttpCacheStore();
        final adapter = _ScriptedAdapter([
          const _ScriptedResponse(
            statusCode: 200,
            body: {
              'success': true,
              'data': [
                {'id': 1, 'nombre': 'Seco de pollo'},
              ],
            },
            headers: {
              'etag': ['W/"v1"'],
              'cache-control': ['no-cache'],
            },
          ),
          const _ScriptedResponse(
            statusCode: 304,
            headers: {
              'etag': ['W/"v1"'],
            },
          ),
        ]);
        final client = _cachedClient(adapter, store);

        final first = await client.getWithMeta(
          'productos',
          queryParameters: {'sucursal_id': 1},
          requiresAuth: false,
        );
        expect(first.data, [
          {'id': 1, 'nombre': 'Seco de pollo'},
        ]);
        expect(first.fromOfflineCache, isFalse);
        expect(adapter.requests[0].headers['If-None-Match'], isNull);

        final second = await client.getWithMeta(
          'productos',
          queryParameters: {'sucursal_id': 1},
          requiresAuth: false,
        );
        expect(adapter.requests[1].headers['If-None-Match'], 'W/"v1"');
        expect(second.data, [
          {'id': 1, 'nombre': 'Seco de pollo'},
        ]);
        // Un 304 fue revalidado por el servidor: no es caché sin conexión.
        expect(second.fromOfflineCache, isFalse);
      },
    );

    test(
      'actualiza caché y ETag cuando el servidor responde 200 con cambios',
      () async {
        final store = MemoryHttpCacheStore();
        final adapter = _ScriptedAdapter([
          const _ScriptedResponse(
            body: {
              'success': true,
              'data': [
                {'id': 1, 'precio': 3.5},
              ],
            },
            headers: {
              'etag': ['W/"v1"'],
            },
          ),
          const _ScriptedResponse(
            body: {
              'success': true,
              'data': [
                {'id': 1, 'precio': 4.0},
              ],
            },
            headers: {
              'etag': ['W/"v2"'],
            },
          ),
          const _ScriptedResponse(statusCode: 304),
        ]);
        final client = _cachedClient(adapter, store);

        await client.get('productos', queryParameters: {'sucursal_id': 1});
        final updated = await client.get(
          'productos',
          queryParameters: {'sucursal_id': 1},
        );
        expect(updated, [
          {'id': 1, 'precio': 4.0},
        ]);
        expect(adapter.requests[1].headers['If-None-Match'], 'W/"v1"');

        final revalidated = await client.get(
          'productos',
          queryParameters: {'sucursal_id': 1},
        );
        expect(adapter.requests[2].headers['If-None-Match'], 'W/"v2"');
        expect(revalidated, [
          {'id': 1, 'precio': 4.0},
        ]);
      },
    );

    test(
      'sin red devuelve lo guardado marcado como fromOfflineCache',
      () async {
        final store = MemoryHttpCacheStore();
        final adapter = _ScriptedAdapter([
          const _ScriptedResponse(
            body: {
              'success': true,
              'data': [
                {'id': 1, 'nombre': 'Bandeja'},
              ],
            },
            headers: {
              'etag': ['W/"v1"'],
            },
          ),
          const _ScriptedResponse(error: SocketException('sin red')),
        ]);
        final client = _cachedClient(adapter, store);

        await client.getWithMeta(
          'productos',
          queryParameters: {'sucursal_id': 1},
        );
        final offline = await client.getWithMeta(
          'productos',
          queryParameters: {'sucursal_id': 1},
        );

        expect(offline.data, [
          {'id': 1, 'nombre': 'Bandeja'},
        ]);
        expect(offline.fromOfflineCache, isTrue);
      },
    );

    test('sin red y sin caché previa propaga NetworkException', () async {
      final store = MemoryHttpCacheStore();
      final adapter = _ScriptedAdapter([
        const _ScriptedResponse(error: SocketException('sin red')),
      ]);
      final client = _cachedClient(adapter, store);

      await expectLater(
        client.get('productos', queryParameters: {'sucursal_id': 1}),
        throwsA(isA<NetworkException>()),
      );
    });

    test('error 500 del servidor no devuelve la caché', () async {
      final store = MemoryHttpCacheStore();
      final adapter = _ScriptedAdapter([
        const _ScriptedResponse(
          body: {
            'success': true,
            'data': [
              {'id': 1},
            ],
          },
          headers: {
            'etag': ['W/"v1"'],
          },
        ),
        const _ScriptedResponse(statusCode: 500, body: {'success': false}),
      ]);
      final client = _cachedClient(adapter, store);

      await client.get('productos', queryParameters: {'sucursal_id': 1});
      await expectLater(
        client.get('productos', queryParameters: {'sucursal_id': 1}),
        throwsA(isA<ServerException>()),
      );
    });

    test(
      'nunca guarda rutas con Cache-Control: no-store ni rutas privadas',
      () async {
        final store = MemoryHttpCacheStore();
        final adapter = _ScriptedAdapter([
          const _ScriptedResponse(
            body: {
              'success': true,
              'data': {'nombre': 'Ana'},
            },
            headers: {
              'etag': ['W/"priv"'],
              'cache-control': ['no-store'],
            },
          ),
          const _ScriptedResponse(
            body: {
              'success': true,
              'data': [
                {'id': 1},
              ],
            },
            headers: {
              'etag': ['W/"cat"'],
              'cache-control': ['no-store'],
            },
          ),
          const _ScriptedResponse(error: SocketException('sin red')),
        ]);
        final client = _cachedClient(adapter, store);

        await client.get('perfil');
        await client.get('productos', queryParameters: {'sucursal_id': 1});
        await expectLater(
          client.get('productos', queryParameters: {'sucursal_id': 1}),
          throwsA(isA<NetworkException>()),
        );
        expect(await client.readCached('perfil'), isNull);
      },
    );

    test('separa la caché por parámetros de consulta (sucursal_id)', () async {
      final store = MemoryHttpCacheStore();
      final adapter = _ScriptedAdapter([
        const _ScriptedResponse(
          body: {
            'success': true,
            'data': [
              {'id': 1},
            ],
          },
          headers: {
            'etag': ['W/"s1"'],
          },
        ),
        const _ScriptedResponse(
          body: {
            'success': true,
            'data': [
              {'id': 2},
            ],
          },
          headers: {
            'etag': ['W/"s2"'],
          },
        ),
        const _ScriptedResponse(statusCode: 304),
      ]);
      final client = _cachedClient(adapter, store);

      await client.get('productos', queryParameters: {'sucursal_id': 1});
      await client.get('productos', queryParameters: {'sucursal_id': 2});
      final fromBranch1 = await client.get(
        'productos',
        queryParameters: {'sucursal_id': 1},
      );

      expect(adapter.requests[1].headers['If-None-Match'], isNull);
      expect(adapter.requests[2].headers['If-None-Match'], 'W/"s1"');
      expect(fromBranch1, [
        {'id': 1},
      ]);
    });
  });
}
