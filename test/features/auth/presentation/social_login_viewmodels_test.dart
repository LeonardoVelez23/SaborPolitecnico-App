import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/get_legal_version_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/sign_out_social_on_session_end.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/social_auth_usecases.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_signup_viewmodels.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/fake_session_controller.dart';
import '../../../helpers/fake_token_storage.dart';
import '../../../helpers/social_fakes.dart';
import '../../../helpers/social_setup.dart';

class _MockLegalVersion extends Mock implements GetLegalVersionUseCase {}

void main() {
  late FakeSocialSignIn provider;
  late FakeTokenStorage storage;
  late SessionCubit session;

  setUp(() {
    provider = FakeSocialSignIn();
    storage = FakeTokenStorage();
    session = createTestSessionCubit(storage);
  });

  tearDown(() => session.close());

  SocialLoginUseCase loginUseCase(RoutedAdapter adapter) =>
      SocialLoginUseCase(socialRepository(provider, adapter));

  group('SocialLoginViewModel', () {
    test('con una cuenta existente inicia la sesión', () async {
      final vm = SocialLoginViewModel(
        loginUseCase(
          RoutedAdapter({'POST auth/social': (200, loginResponseJson())}),
        ),
        session,
      );

      await vm.signIn(SocialProvider.google);

      expect(session.state, SessionStatus.authenticated);
      expect(storage.token, 'jwt-cliente');
      expect(vm.state.error, isNull);
      expect(vm.state.isBusy, isFalse);
      await vm.close();
    });

    test('cerrar la ventana de Google no muestra error', () async {
      provider.token = null;
      final vm = SocialLoginViewModel(loginUseCase(RoutedAdapter({})), session);

      await vm.signIn(SocialProvider.google);

      expect(vm.state.error, isNull);
      expect(vm.state.next, isNull);
      expect(vm.state.isBusy, isFalse);
      expect(session.state, isNot(SessionStatus.authenticated));
      await vm.close();
    });

    test('cuenta nueva: pide completar el registro', () async {
      final vm = SocialLoginViewModel(
        loginUseCase(
          RoutedAdapter({
            'POST auth/social': (
              409,
              conflictBody('completar_registro', {
                'nombres': 'Ana',
                'apellidos': 'Mera',
                'correo': 'ana@gmail.com',
              }),
            ),
          }),
        ),
        session,
      );

      await vm.signIn(SocialProvider.google);

      expect(vm.state.next, isA<SocialNeedsRegistration>());
      vm.consumeNext();
      expect(vm.state.next, isNull);
      await vm.close();
    });

    test('sin red muestra un error claro', () async {
      provider.error = SocialSignInError.network;
      final vm = SocialLoginViewModel(loginUseCase(RoutedAdapter({})), session);

      await vm.signIn(SocialProvider.google);

      expect(vm.state.error, isNotNull);
      await vm.close();
    });
  });

  group('completar el registro', () {
    late _MockLegalVersion legal;

    setUp(() {
      legal = _MockLegalVersion();
      when(() => legal()).thenAnswer((_) async => const Success('2026-12-01'));
      provider.current = 'token-vigente';
    });

    CompleteSocialRegistrationViewModel build(RoutedAdapter adapter) {
      final repository = socialRepository(provider, adapter);
      return CompleteSocialRegistrationViewModel(
        CompleteSocialRegistrationUseCase(repository),
        legal,
        SocialLoginUseCase(repository),
        session,
      );
    }

    test('crea la cuenta con los términos vigentes e inicia sesión', () async {
      final adapter = RoutedAdapter({
        'POST auth/social/registro': (201, loginResponseJson()),
      });
      final vm = build(adapter);
      await vm.loadLegalVersion();
      vm.setAcceptedTerms(accepted: true);

      await vm.submit(
        identificacion: ' 1312345678 ',
        nombres: 'Ana',
        apellidos: 'Mera',
        telefono: '',
      );

      expect(vm.state.status, RegisterStatus.success);
      expect(session.state, SessionStatus.authenticated);
      final body = adapter.requests.single.data as Map;
      expect(body['identificacion'], '1312345678');
      expect(body['version_legal'], '2026-12-01');
      expect(body['acepta_terminos'], true);
      await vm.close();
      // Terminado con éxito: cerrar la pantalla no vuelve a cerrar Google.
      expect(provider.signOuts, 1);
    });

    test('sin aceptar los términos no llama al servidor', () async {
      final adapter = RoutedAdapter({});
      final vm = build(adapter);
      await vm.loadLegalVersion();

      await vm.submit(
        identificacion: '1312345678',
        nombres: 'Ana',
        apellidos: 'Mera',
        telefono: '',
      );

      expect(vm.state.error, isNotNull);
      expect(adapter.requests, isEmpty);
      await vm.close();
    });

    test('salir sin terminar cierra la sesión de Google', () async {
      final vm = build(RoutedAdapter({}));
      await vm.close();
      expect(provider.current, isNull);
    });
  });

  group('vincular la cuenta', () {
    LinkSocialAccountViewModel build(RoutedAdapter adapter) {
      final repository = socialRepository(provider, adapter);
      return LinkSocialAccountViewModel(
        LinkSocialAccountUseCase(repository),
        SocialLoginUseCase(repository),
        session,
      );
    }

    setUp(() => provider.current = 'token-vigente');

    test('con la contraseña correcta vincula e inicia sesión', () async {
      final adapter = RoutedAdapter({
        'POST auth/social/vincular': (200, loginResponseJson()),
      });
      final vm = build(adapter);

      await vm.submit('Segura#2026');

      expect(vm.state.status, LinkStatus.success);
      expect(session.state, SessionStatus.authenticated);
      await vm.close();
    });

    test('contraseña incorrecta: error y se puede reintentar', () async {
      final vm = build(
        RoutedAdapter({
          'POST auth/social/vincular': (
            401,
            {'success': false, 'message': 'Contraseña incorrecta'},
          ),
        }),
      );

      await vm.submit('mala');

      expect(vm.state.status, LinkStatus.failure);
      expect(vm.state.error?.message, 'Contraseña incorrecta');
      expect(provider.current, 'token-vigente');
      vm.clearError();
      expect(vm.state.error, isNull);
      await vm.close();
      expect(provider.current, isNull);
    });

    test('contraseña vacía no llama al servidor', () async {
      final adapter = RoutedAdapter({});
      final vm = build(adapter);
      await vm.submit('');
      expect(vm.state.error, isNotNull);
      expect(adapter.requests, isEmpty);
      await vm.close();
    });
  });

  test('cerrar sesión o que venza también cierra Google y Firebase', () async {
    await session.start('jwt-cliente');
    provider.current = 'token';
    final sub = signOutSocialOnSessionEnd(session.stream, provider.signOut);

    await session.end();
    await Future<void>.delayed(Duration.zero);

    expect(provider.signOuts, 1);
    expect(provider.current, isNull);
    await sub.cancel();
  });
}
