import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/network/dio_factory.dart';

import '../../helpers/fake_token_storage.dart';

import '../../helpers/stub_adapter.dart';

ApiClient clientWith(StubAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
    ..httpClientAdapter = adapter;
  return ApiClient(dio);
}

void main() {
  test('devuelve solo data cuando success es true', () async {
    final client = clientWith(
      StubAdapter(
        body: {
          'success': true,
          'message': 'ok',
          'data': [
            {'id': 1},
          ],
        },
      ),
    );

    final data = await client.get('productos');

    expect(data, [
      {'id': 1},
    ]);
  });

  test('createDio construye la URL bajo /api/v1', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': null});
    final dio = createDio(
      tokenStorage: FakeTokenStorage(),
      onUnauthorized: () {},
      baseUrl: 'https://api.test/api/v1',
    )..httpClientAdapter = adapter;

    await ApiClient(dio).get('productos');

    expect(
      adapter.lastRequest!.uri.toString(),
      'https://api.test/api/v1/productos',
    );
  });

  test('sin campo data devuelve el cuerpo completo (auth/login)', () async {
    final client = clientWith(
      StubAdapter(body: {'success': true, 'token': 'jwt', 'user': {}}),
    );

    final body = await client.post('auth/login', requiresAuth: false);

    expect(body, {'success': true, 'token': 'jwt', 'user': {}});
  });

  test('lanza ServerException si success es false', () {
    final client = clientWith(
      StubAdapter(body: {'success': false, 'message': 'No disponible'}),
    );

    expect(
      client.get('productos'),
      throwsA(
        isA<ServerException>().having(
          (e) => e.message,
          'message',
          'No disponible',
        ),
      ),
    );
  });

  test('400 se convierte en ServerException con mensaje y código', () {
    final client = clientWith(
      StubAdapter(
        statusCode: 400,
        body: {'success': false, 'message': 'Stock insuficiente'},
      ),
    );

    expect(
      client.post('pedidos', data: {}),
      throwsA(
        isA<ServerException>()
            .having((e) => e.message, 'message', 'Stock insuficiente')
            .having((e) => e.statusCode, 'statusCode', 400),
      ),
    );
  });

  test('401 se convierte en UnauthorizedException con el mensaje del API', () {
    final client = clientWith(
      StubAdapter(
        statusCode: 401,
        body: {'success': false, 'message': 'Credenciales inválidas'},
      ),
    );

    expect(
      client.post('auth/login', data: {}, requiresAuth: false),
      throwsA(
        isA<UnauthorizedException>().having(
          (e) => e.message,
          'message',
          'Credenciales inválidas',
        ),
      ),
    );
  });

  test('500 sin cuerpo usa un mensaje genérico', () {
    final client = clientWith(StubAdapter(statusCode: 500, body: null));

    expect(
      client.get('productos'),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500),
      ),
    );
  });

  test('error de conexión se convierte en NetworkException', () {
    final client = clientWith(
      StubAdapter(error: const SocketException('sin red')),
    );

    expect(client.get('productos'), throwsA(isA<NetworkException>()));
  });
}
