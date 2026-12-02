import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/network/auth_interceptor.dart';

import '../../helpers/fake_token_storage.dart';
import '../../helpers/stub_adapter.dart';

void main() {
  late FakeTokenStorage storage;
  late int unauthorizedCalls;

  ApiClient clientWith(StubAdapter adapter) {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        AuthInterceptor(
          tokenStorage: storage,
          onUnauthorized: () => unauthorizedCalls++,
        ),
      );
    return ApiClient(dio);
  }

  setUp(() {
    storage = FakeTokenStorage('jwt-123');
    unauthorizedCalls = 0;
  });

  test('añade el Bearer token en rutas protegidas', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': null});

    await clientWith(adapter).get('pedidos');

    expect(adapter.lastRequest!.headers['Authorization'], 'Bearer jwt-123');
  });

  test('no añade token en rutas públicas', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': null});

    await clientWith(adapter).post('auth/login', requiresAuth: false);

    expect(adapter.lastRequest!.headers.containsKey('Authorization'), isFalse);
  });

  test('un 401 en ruta protegida cierra la sesión', () async {
    final client = clientWith(StubAdapter(statusCode: 401, body: {}));

    await expectLater(client.get('pedidos'), throwsA(anything));

    expect(unauthorizedCalls, 1);
  });

  test('un 401 en el login no cierra la sesión', () async {
    final client = clientWith(StubAdapter(statusCode: 401, body: {}));

    await expectLater(
      client.post('auth/login', requiresAuth: false),
      throwsA(anything),
    );

    expect(unauthorizedCalls, 0);
  });

  test('401 reautenticacion_requerida no cierra la sesión', () async {
    final client = clientWith(
      StubAdapter(
        statusCode: 401,
        body: {
          'success': false,
          'message': 'Vuelve a entrar con Google',
          'codigo': 'reautenticacion_requerida',
        },
      ),
    );

    await expectLater(
      client.delete('auth/social/google'),
      throwsA(
        isA<ServerException>().having(
          (e) => e.apiCode,
          'apiCode',
          'reautenticacion_requerida',
        ),
      ),
    );

    expect(unauthorizedCalls, 0);
  });
}
