import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/auth_remote_datasource.dart';

import '../../../helpers/api_client_stub.dart';
import '../../../helpers/registration_fixtures.dart';
import '../../../helpers/stub_adapter.dart';

void main() {
  test('register envía los campos y la aceptación legal, sin token', () async {
    final adapter = StubAdapter(
      statusCode: 201,
      body: {
        'success': true,
        'data': {'id': 1},
      },
    );

    await AuthRemoteDataSourceImpl(
      apiClientWith(adapter),
    ).register(registration(telefono: null));

    final request = adapter.lastRequest!;
    expect(request.method, 'POST');
    expect(request.path, 'clientes');
    expect(request.data, {
      'identificacion': '1312345678',
      'nombres': 'Ana',
      'apellidos': 'Mera',
      'correo_electronico': 'ana@espam.edu.ec',
      'tipo_cliente': 'Estudiante',
      'contrasenia': 'Segura#2026',
      'acepta_terminos': true,
      'version_legal': '2026-11-13',
    });
    expect(request.headers.containsKey('Authorization'), isFalse);
  });

  test('getLegalVersion lee data.version', () async {
    final adapter = StubAdapter(
      body: {
        'success': true,
        'data': {'version': '2026-11-13', 'documentos': []},
      },
    );

    final version = await AuthRemoteDataSourceImpl(
      apiClientWith(adapter),
    ).getLegalVersion();

    expect(version, '2026-11-13');
    expect(adapter.lastRequest!.path, 'legal');
  });

  test('getLegalVersion sin versión lanza ServerException', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': {}});

    expect(
      AuthRemoteDataSourceImpl(apiClientWith(adapter)).getLegalVersion(),
      throwsA(isA<ServerException>()),
    );
  });

  test('resetPassword usa los nombres de campo del backend', () async {
    final adapter = StubAdapter(body: {'success': true, 'message': 'ok'});

    await AuthRemoteDataSourceImpl(apiClientWith(adapter)).resetPassword(
      email: 'ana@espam.edu.ec',
      otp: '123456',
      newPassword: 'Nueva#2026',
    );

    expect(adapter.lastRequest!.path, 'auth/reset-password');
    expect(adapter.lastRequest!.data, {
      'email': 'ana@espam.edu.ec',
      'otp': '123456',
      'newPassword': 'Nueva#2026',
    });
  });
}
