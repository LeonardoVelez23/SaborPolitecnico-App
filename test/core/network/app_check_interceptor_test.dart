import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/app_check/app_check_token_source.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/network/app_check_interceptor.dart';
import 'package:sabor_politecnico/core/network/auth_interceptor.dart';

import '../../helpers/fake_token_storage.dart';
import '../../helpers/stub_adapter.dart';

class _FakeSource implements AppCheckTokenSource {
  _FakeSource(this._token);

  final Future<String?> Function() _token;
  int calls = 0;

  @override
  Future<String?> token() {
    calls++;
    return _token();
  }
}

void main() {
  var unauthorizedCalls = 0;
  setUp(() => unauthorizedCalls = 0);

  ApiClient clientWith(StubAdapter adapter, AppCheckTokenSource source) =>
      ApiClient(
        Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
          ..httpClientAdapter = adapter
          ..interceptors.addAll([
            AuthInterceptor(
              tokenStorage: FakeTokenStorage('jwt-123'),
              onUnauthorized: () => unauthorizedCalls++,
            ),
            AppCheckInterceptor(
              source,
              timeout: const Duration(milliseconds: 20),
            ),
          ]),
      );

  StubAdapter ok() => StubAdapter(body: {'success': true, 'data': null});

  test('añade el token de App Check, también en rutas públicas', () async {
    final adapter = ok();
    await clientWith(
      adapter,
      _FakeSource(() async => 'app-1'),
    ).post('clientes', requiresAuth: false);
    expect(adapter.lastRequest!.headers[appCheckHeader], 'app-1');
  });

  test('los GET no esperan a App Check', () async {
    final adapter = ok();
    final source = _FakeSource(() async => 'app-1');
    await clientWith(adapter, source).get('productos');
    expect(adapter.lastRequest!.headers.containsKey(appCheckHeader), isFalse);
    expect(source.calls, 0);
  });

  for (final (name, source) in [
    ('no hay token', _FakeSource(() async => null)),
    ('falla', _FakeSource(() async => throw StateError('sin Play'))),
    ('tarda demasiado', _FakeSource(() => Completer<String?>().future)),
  ]) {
    test('si $name, la petición sale sin la cabecera', () async {
      final adapter = ok();
      await clientWith(adapter, source).post('pedidos');
      expect(adapter.lastRequest!.headers.containsKey(appCheckHeader), isFalse);
    });
  }

  test('un 401 app_check no cierra la sesión y muestra el mensaje', () async {
    final client = clientWith(
      StubAdapter(
        statusCode: 401,
        body: {
          'success': false,
          'codigo': 'app_check',
          'message': 'Actualiza la app',
        },
      ),
      const NoopAppCheckTokenSource(),
    );
    await expectLater(
      client.post('pagos/payphone/preparar'),
      throwsA(
        isA<ServerException>().having((e) => e.apiCode, 'apiCode', 'app_check'),
      ),
    );
    expect(unauthorizedCalls, 0);
  });
}
