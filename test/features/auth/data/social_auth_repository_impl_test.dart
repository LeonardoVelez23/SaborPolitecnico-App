import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/social_auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/social_auth_repository_impl.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/social_fakes.dart';

const google = SocialProvider.google;

Map<String, dynamic> conflict(String codigo, Map<String, dynamic> datos) => {
  'success': false,
  'message': 'Falta un paso',
  'codigo': codigo,
  'data': datos,
};

void main() {
  late FakeSocialSignIn provider;
  late RoutedAdapter adapter;

  SocialAuthRepositoryImpl repo(Map<String, (int, Object?)> routes) {
    adapter = RoutedAdapter(routes);
    final client = ApiClient(
      Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
        ..httpClientAdapter = adapter,
    );
    return SocialAuthRepositoryImpl(
      SocialAuthRemoteDataSourceImpl(client),
      provider,
    );
  }

  setUp(() => provider = FakeSocialSignIn());

  group('signIn', () {
    test('cuenta existente: devuelve la sesión y cierra Firebase', () async {
      final r = repo({'POST auth/social': (200, loginResponseJson())});

      final result = await r.signIn(google);

      final outcome = (result as Success<SocialLoginOutcome>).value;
      expect(outcome, isA<SocialSignedIn>());
      expect((outcome as SocialSignedIn).session.token, 'jwt-cliente');
      expect(adapter.requests.single.data, {'id_token': 'firebase-id-token'});
      expect(provider.current, isNull);
    });

    test(
      '409 completar_registro: datos del proveedor, Firebase sigue',
      () async {
        final r = repo({
          'POST auth/social': (
            409,
            conflict('completar_registro', {
              'nombres': 'Ana María',
              'apellidos': 'Pérez',
              'correo': 'ana@gmail.com',
            }),
          ),
        });

        final result = await r.signIn(google);

        final outcome = (result as Success).value as SocialNeedsRegistration;
        expect(outcome.profile.nombres, 'Ana María');
        expect(outcome.profile.apellidos, 'Pérez');
        expect(outcome.profile.correo, 'ana@gmail.com');
        expect(provider.current, isNotNull);
      },
    );

    test('409 vincular_cuenta: pide la contraseña de ese correo', () async {
      final r = repo({
        'POST auth/social': (
          409,
          conflict('vincular_cuenta', {'correo': 'ana@espam.edu.ec'}),
        ),
      });

      final result = await r.signIn(google);

      expect(
        (result as Success).value,
        isA<SocialNeedsLink>().having(
          (o) => o.correo,
          'correo',
          'ana@espam.edu.ec',
        ),
      );
    });

    test(
      'cerrar la ventana de Google no es un error ni llama al servidor',
      () async {
        provider.token = null;
        final r = repo({});

        final result = await r.signIn(google);

        expect((result as Success).value, isA<SocialLoginCancelled>());
        expect(adapter.requests, isEmpty);
      },
    );

    test('sin conexión con Google: fallo de red', () async {
      provider.error = SocialSignInError.network;
      final result = await repo({}).signIn(google);
      expect((result as Failed).failure, isA<NetworkFailure>());
    });

    test(
      '503 (Firebase sin configurar en el servidor): fallo y cierra Firebase',
      () async {
        final r = repo({
          'POST auth/social': (
            503,
            {'success': false, 'message': 'Ingreso con Google no disponible'},
          ),
        });

        final result = await r.signIn(google);

        expect((result as Failed).failure, isA<ServerFailure>());
        expect(provider.current, isNull);
      },
    );
  });

  test('503 social_no_disponible: Google no disponible', () async {
    final r = repo({
      'POST auth/social': (
        503,
        {
          'success': false,
          'message': 'No disponible',
          'codigo': 'social_no_disponible',
        },
      ),
    });

    final result = await r.signIn(google);

    expect(
      (result as Failed).failure.code,
      MessageCode.socialSignInUnavailable,
    );
  });

  group('completar registro y vincular', () {
    const data = SocialRegistration(
      identificacion: '1312345678',
      nombres: 'Ana',
      apellidos: 'Mera',
      telefono: '',
      aceptaTerminos: true,
      versionLegal: '2026-12-01',
    );

    test('registro envía el token vigente y los datos', () async {
      provider.current = 'token-vigente';
      final r = repo({'POST auth/social/registro': (201, loginResponseJson())});

      final result = await r.completeRegistration(data);

      expect(result, isA<Success>());
      final body = adapter.requests.single.data as Map;
      expect(body['id_token'], 'token-vigente');
      expect(body['identificacion'], '1312345678');
      expect(body['acepta_terminos'], true);
      expect(body['version_legal'], '2026-12-01');
      expect(body.containsKey('contrasenia'), isFalse);
      expect(provider.current, isNull);
    });

    test('sin sesión de Google: pide volver a entrar', () async {
      final result = await repo({}).completeRegistration(data);
      expect((result as Failed).failure.code, MessageCode.socialSessionLost);
    });

    test('vincular con contraseña incorrecta: 401 y Firebase sigue', () async {
      provider.current = 'token-vigente';
      final r = repo({
        'POST auth/social/vincular': (
          401,
          {'success': false, 'message': 'Contraseña incorrecta'},
        ),
      });

      final result = await r.link('mala');

      expect(result, isA<Failed>());
      expect(adapter.requests.single.data, {
        'id_token': 'token-vigente',
        'contrasenia': 'mala',
      });
      expect(provider.current, 'token-vigente');
    });
  });

  group('proveedores vinculados', () {
    test('se leen de GET perfil', () async {
      final r = repo({
        'GET perfil': (
          200,
          {
            'success': true,
            'data': {
              'clave_propia': false,
              'proveedores_vinculados': [
                {'proveedor': 'google', 'correo': 'ana@gmail.com'},
                {'proveedor': 'apple', 'correo': null},
              ],
            },
          },
        ),
      });

      final linked =
          ((await r.linkedProviders()) as Success).value as LinkedProviders;

      expect(linked.providers, {google});
      expect(linked.hasPassword, isFalse);
      expect(linked.canUnlink(google), isFalse);
    });

    test('sin contraseña, desvincular vuelve a pedir Google', () async {
      final r = repo({
        'DELETE auth/social/google': (
          200,
          {
            'success': true,
            'data': {'proveedores': <String>[]},
          },
        ),
      });

      final result = await r.unlink(google, hasPassword: false);

      expect((result as Success).value, isTrue);
      expect(provider.signIns, 1);
      expect(adapter.requests.single.data, {'id_token': 'firebase-id-token'});
      expect(provider.current, isNull);
    });

    test(
      '401 reautenticacion_requerida: reintenta una vez con Google',
      () async {
        final r = repo({
          'DELETE auth/social/google': (
            401,
            {
              'success': false,
              'message': 'Vuelve a entrar con Google',
              'codigo': 'reautenticacion_requerida',
            },
          ),
        });
        final result = await r.unlink(google, hasPassword: true);

        // Ambos intentos reciben 401: el segundo ya no reintenta.
        expect(result, isA<Failed>());
        expect(adapter.requests.length, 2);
        expect(adapter.requests.last.data, {'id_token': 'firebase-id-token'});
        expect(provider.signIns, 1);
      },
    );

    test('con contraseña basta la sesión', () async {
      final r = repo({
        'DELETE auth/social/google': (200, {'success': true, 'data': {}}),
      });

      await r.unlink(google, hasPassword: true);

      expect(provider.signIns, 0);
      expect(adapter.requests.single.data, isNull);
    });
  });
}
