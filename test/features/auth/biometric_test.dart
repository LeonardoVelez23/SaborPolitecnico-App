import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/security/biometric_authenticator.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/biometric_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/models/biometric_login_model.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/biometric_repository_impl.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/biometric_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/biometric_usecases.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/login_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_offer_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_offer_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/biometric_offer_listener.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/biometric_reset_tile.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/biometric_fakes.dart';
import '../../helpers/fake_session_controller.dart';
import '../../helpers/fake_token_storage.dart';

class _MockRemote extends Mock implements BiometricRemoteDataSource {}

class _MockRepository extends Mock implements BiometricRepository {}

class _MockLogin extends Mock implements LoginUseCase {}

const _credencial = '7.secreto-anterior';
const _nueva = '7.secreto-nuevo';

Map<String, dynamic> biometricResponseJson() => {
  ...loginResponseJson(),
  'credencial': _nueva,
};

void main() {
  group('datos', () {
    late _MockRemote remote;
    late FakeBiometricStorage storage;
    late BiometricRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      storage = FakeBiometricStorage();
      repository = BiometricRepositoryImpl(remote, storage);
    });

    test('la respuesta del ingreso trae la sesión y la credencial nueva', () {
      final model = BiometricLoginModel.fromJson(biometricResponseJson());

      expect(model.credential, _nueva);
      expect(model.login.toEntity(), clienteSession);
      expect(
        () => BiometricLoginModel.fromJson(loginResponseJson()),
        throwsA(isA<ServerException>()),
      );
    });

    test('activar guarda la credencial en el teléfono', () async {
      when(
        () => remote.enableBiometric(device: any(named: 'device')),
      ).thenAnswer((_) async => _credencial);

      final result = await repository.enableBiometric();

      expect(result, isA<Success<void>>());
      expect(storage.credential, _credencial);
      expect(await repository.hasBiometricCredential(), isTrue);
    });

    test('ingresar reemplaza la credencial por la nueva', () async {
      storage.credential = _credencial;
      when(() => remote.loginWithBiometric(_credencial)).thenAnswer(
        (_) async => BiometricLoginModel.fromJson(biometricResponseJson()),
      );

      final result = await repository.loginWithBiometric();

      expect((result as Success).value, clienteSession);
      expect(storage.credential, _nueva);
    });

    test('si el servidor la rechaza, se borra del teléfono', () async {
      storage.credential = _credencial;
      when(
        () => remote.loginWithBiometric(_credencial),
      ).thenThrow(const UnauthorizedException('no válida'));

      final result = await repository.loginWithBiometric();

      expect((result as Failed).failure.code, MessageCode.biometricRevoked);
      expect(storage.credential, isNull);
    });

    test('sin credencial no llama al servidor', () async {
      final result = await repository.loginWithBiometric();

      expect((result as Failed).failure.code, MessageCode.biometricRevoked);
      verifyNever(() => remote.loginWithBiometric(any()));
    });

    test('desactivar la borra aunque el servidor falle', () async {
      storage.credential = _credencial;
      when(
        () => remote.disableBiometric(_credencial),
      ).thenThrow(const NetworkException());

      final result = await repository.disableBiometric();

      expect(result, isA<Success<void>>());
      expect(storage.credential, isNull);
      verify(() => remote.disableBiometric(_credencial)).called(1);
    });
  });

  group('casos de uso', () {
    late _MockRepository repository;
    late FakeBiometricAuthenticator authenticator;

    setUp(() {
      repository = _MockRepository();
      authenticator = FakeBiometricAuthenticator();
    });

    test('ingresar pide la huella antes de usar la credencial', () async {
      when(
        repository.loginWithBiometric,
      ).thenAnswer((_) async => const Success(clienteSession));

      final result = await LoginWithBiometricUseCase(repository, authenticator)(
        reason: 'Verifica',
      );

      expect((result as Success).value, clienteSession);
      expect(authenticator.reasons, ['Verifica']);
    });

    test('si se cancela o falla la huella no usa la credencial', () async {
      for (final (check, code) in [
        (BiometricCheck.cancelled, MessageCode.biometricCancelled),
        (BiometricCheck.failed, MessageCode.biometricFailed),
        (BiometricCheck.unavailable, MessageCode.biometricUnavailable),
      ]) {
        authenticator.result = check;
        final result = await LoginWithBiometricUseCase(
          repository,
          authenticator,
        )(reason: 'r');
        expect((result as Failed).failure.code, code);
      }
      verifyNever(repository.loginWithBiometric);
    });

    test('el personal no entra a la app', () async {
      when(
        repository.loginWithBiometric,
      ).thenAnswer((_) async => Success(sessionWithRole(UserRole.cajero)));

      final result = await LoginWithBiometricUseCase(repository, authenticator)(
        reason: 'r',
      );

      expect((result as Failed).failure.code, MessageCode.staffNotAllowed);
    });

    test('activar pide la huella y olvida un "Ahora no" anterior', () async {
      when(
        repository.enableBiometric,
      ).thenAnswer((_) async => const Success(null));
      when(
        () => repository.setBiometricOfferDeclined(any()),
      ).thenAnswer((_) async {});

      final result = await EnableBiometricLoginUseCase(
        repository,
        authenticator,
      )(reason: 'Activa');

      expect(result, isA<Success<void>>());
      expect(authenticator.reasons, ['Activa']);
      verify(repository.enableBiometric).called(1);
      verify(() => repository.setBiometricOfferDeclined(false)).called(1);
    });

    test('si se cancela la huella no se activa', () async {
      authenticator.result = BiometricCheck.cancelled;

      final result = await EnableBiometricLoginUseCase(
        repository,
        authenticator,
      )(reason: 'r');

      expect((result as Failed).failure.code, MessageCode.biometricCancelled);
      verifyNever(repository.enableBiometric);
    });

    test(
      'se ofrece solo con huella, sin credencial y sin "Ahora no"',
      () async {
        final useCase = ShouldOfferBiometricUseCase(repository, authenticator);
        for (final (available, credential, declined, expected) in [
          (true, false, false, true),
          (false, false, false, false),
          (true, true, false, false),
          (true, false, true, false),
        ]) {
          authenticator.available = available;
          when(
            repository.hasBiometricCredential,
          ).thenAnswer((_) async => credential);
          when(
            repository.isBiometricOfferDeclined,
          ).thenAnswer((_) async => declined);

          expect(await useCase(), expected, reason: '$available $credential');
        }
      },
    );

    test('restablecer quita la credencial y el "Ahora no"', () async {
      when(
        repository.disableBiometric,
      ).thenAnswer((_) async => const Success(null));
      when(
        () => repository.setBiometricOfferDeclined(any()),
      ).thenAnswer((_) async {});

      final result = await ResetBiometricUseCase(repository)();

      expect(result, isA<Success<void>>());
      verify(repository.disableBiometric).called(1);
      verify(() => repository.setBiometricOfferDeclined(false)).called(1);
    });
  });

  group('oferta tras ingresar con contraseña', () {
    late _MockRemote remote;
    late FakeBiometricStorage storage;
    late FakeBiometricAuthenticator authenticator;
    late BiometricRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      storage = FakeBiometricStorage();
      authenticator = FakeBiometricAuthenticator();
      repository = BiometricRepositoryImpl(remote, storage);
      when(
        () => remote.enableBiometric(device: any(named: 'device')),
      ).thenAnswer((_) async => _credencial);
      when(() => remote.disableBiometric(any())).thenAnswer((_) async {});
    });

    BiometricOfferViewModel offer() => BiometricOfferViewModel(
      ShouldOfferBiometricUseCase(repository, authenticator),
      EnableBiometricLoginUseCase(repository, authenticator),
      DeclineBiometricOfferUseCase(repository),
    );

    BiometricSettingsViewModel settings() => BiometricSettingsViewModel(
      GetBiometricStatusUseCase(repository, authenticator),
      ResetBiometricUseCase(repository),
    );

    Widget shell(BiometricOfferViewModel viewModel) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: appLocales,
      home: BlocProvider.value(
        value: viewModel,
        child: const BiometricOfferListener(child: Scaffold()),
      ),
    );

    Future<void> login(
      WidgetTester tester,
      BiometricOfferViewModel viewModel,
    ) async {
      await tester.pumpWidget(shell(viewModel));
      await viewModel.check();
      await tester.pumpAndSettle();
    }

    testWidgets('pregunta una vez y "Activar" guarda la credencial', (
      tester,
    ) async {
      final viewModel = offer();
      addTearDown(viewModel.close);
      await login(tester, viewModel);

      expect(find.text('¿Activar el inicio con huella o rostro?'), findsOne);
      await tester.tap(find.byKey(const Key('biometric_offer_accept')));
      await tester.pumpAndSettle();

      expect(storage.credential, _credencial);
      expect(viewModel.state.status, BiometricOfferStatus.enabled);
      expect(find.text('Ingreso con huella o rostro activado.'), findsOne);

      // Siguiente inicio de sesión: ya hay credencial, no se pregunta.
      final next = offer();
      addTearDown(next.close);
      await login(tester, next);
      expect(
        find.text('¿Activar el inicio con huella o rostro?'),
        findsNothing,
      );
    });

    testWidgets('"Ahora no" no vuelve a preguntar; restablecer sí', (
      tester,
    ) async {
      final first = offer();
      addTearDown(first.close);
      await login(tester, first);
      await tester.tap(find.byKey(const Key('biometric_offer_decline')));
      await tester.pumpAndSettle();

      expect(storage.declined, isTrue);
      expect(storage.credential, isNull);
      expect(authenticator.reasons, isEmpty);

      final second = offer();
      addTearDown(second.close);
      await login(tester, second);
      expect(second.state.status, BiometricOfferStatus.none);
      expect(
        find.text('¿Activar el inicio con huella o rostro?'),
        findsNothing,
      );

      final profile = settings();
      addTearDown(profile.close);
      await profile.load();
      await profile.reset();
      expect(storage.declined, isFalse);

      final third = offer();
      addTearDown(third.close);
      await login(tester, third);
      expect(find.text('¿Activar el inicio con huella o rostro?'), findsOne);
    });

    testWidgets('cancelar la huella al activar vuelve a ofrecerlo después', (
      tester,
    ) async {
      authenticator.result = BiometricCheck.cancelled;
      final viewModel = offer();
      addTearDown(viewModel.close);
      await login(tester, viewModel);
      await tester.tap(find.byKey(const Key('biometric_offer_accept')));
      await tester.pumpAndSettle();

      expect(
        viewModel.state,
        const BiometricOfferState(status: BiometricOfferStatus.none),
      );
      expect(storage.credential, isNull);
      expect(storage.declined, isFalse);
    });

    test('sin huella en el teléfono no se ofrece', () async {
      authenticator.available = false;
      final viewModel = offer();
      addTearDown(viewModel.close);

      await viewModel.check();

      expect(viewModel.state.status, BiometricOfferStatus.none);
    });

    test('con la credencial de otra cuenta no se ofrece', () async {
      storage.credential = '9.de-otra-cuenta';
      final viewModel = offer();
      addTearDown(viewModel.close);

      await viewModel.check();

      expect(viewModel.state.status, BiometricOfferStatus.none);
    });
  });

  group('vistas', () {
    late _MockRepository repository;
    late FakeBiometricAuthenticator authenticator;
    late FakeTokenStorage tokens;
    late SessionCubit session;

    setUp(() {
      repository = _MockRepository();
      authenticator = FakeBiometricAuthenticator();
      tokens = FakeTokenStorage();
      session = createTestSessionCubit(tokens);
      when(repository.hasBiometricCredential).thenAnswer((_) async => true);
    });

    tearDown(() => session.close());

    LoginViewModel loginViewModel() => LoginViewModel(
      _MockLogin(),
      session,
      GetBiometricStatusUseCase(repository, authenticator),
      LoginWithBiometricUseCase(repository, authenticator),
    );

    Widget app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: appLocales,
      home: Scaffold(body: child),
    );

    testWidgets('el login ofrece la huella y con ella inicia la sesión', (
      tester,
    ) async {
      when(
        repository.loginWithBiometric,
      ).thenAnswer((_) async => const Success(clienteSession));
      final viewModel = loginViewModel();
      addTearDown(viewModel.close);
      await viewModel.loadBiometric();

      await tester.pumpWidget(
        app(BlocProvider.value(value: viewModel, child: const LoginView())),
      );
      final button = find.byKey(const Key('login_biometric'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(authenticator.reasons.single, contains('Verifica tu identidad'));
      expect(tokens.token, 'jwt-cliente');
      expect(session.state, SessionStatus.authenticated);
      // Cancela el temporizador de inactividad de la sesión.
      await session.end();
    });

    testWidgets('al abrir el login no pide la huella hasta tocar el botón', (
      tester,
    ) async {
      final viewModel = loginViewModel();
      addTearDown(viewModel.close);

      await tester.pumpWidget(
        app(BlocProvider.value(value: viewModel, child: const LoginView())),
      );
      // Como en la app: la huella se revisa ya abierta la pantalla.
      await viewModel.loadBiometric();
      await tester.pump();

      expect(find.byKey(const Key('login_biometric')), findsOneWidget);
      expect(authenticator.reasons, isEmpty);
      expect(session.state, isNot(SessionStatus.authenticated));
    });

    testWidgets('sin huella activada no hay botón', (tester) async {
      when(repository.hasBiometricCredential).thenAnswer((_) async => false);
      final viewModel = loginViewModel();
      addTearDown(viewModel.close);
      await viewModel.loadBiometric();

      await tester.pumpWidget(
        app(BlocProvider.value(value: viewModel, child: const LoginView())),
      );

      expect(find.byKey(const Key('login_biometric')), findsNothing);
    });

    test('cancelar la huella no muestra error', () async {
      authenticator.result = BiometricCheck.cancelled;
      final viewModel = loginViewModel();
      addTearDown(viewModel.close);
      await viewModel.loadBiometric();

      await viewModel.submitBiometric(reason: 'r');

      expect(viewModel.state.status, LoginStatus.initial);
      expect(viewModel.state.error, isNull);
      expect(viewModel.state.biometricEnabled, isTrue);
    });

    test('si la credencial ya no vale, quita el botón y lo explica', () async {
      when(repository.loginWithBiometric).thenAnswer(
        (_) async => Failed(AppFailure(MessageCode.biometricRevoked)),
      );
      final viewModel = loginViewModel();
      addTearDown(viewModel.close);
      await viewModel.loadBiometric();

      await viewModel.submitBiometric(reason: 'r');

      expect(viewModel.state.biometricEnabled, isFalse);
      expect(viewModel.state.error?.code, MessageCode.biometricRevoked);
    });

    testWidgets('Perfil restablece la huella tras confirmar', (tester) async {
      when(
        repository.disableBiometric,
      ).thenAnswer((_) async => const Success(null));
      when(
        () => repository.setBiometricOfferDeclined(any()),
      ).thenAnswer((_) async {});
      final viewModel = BiometricSettingsViewModel(
        GetBiometricStatusUseCase(repository, authenticator),
        ResetBiometricUseCase(repository),
      );
      addTearDown(viewModel.close);
      await viewModel.load();

      await tester.pumpWidget(
        app(
          BlocProvider.value(
            value: viewModel,
            child: const BiometricResetTile(),
          ),
        ),
      );
      expect(find.byType(SwitchListTile), findsNothing);
      expect(find.text('Restablecer huella o rostro'), findsOneWidget);

      // Cancelar no restablece.
      await tester.tap(find.byKey(const Key('profile_biometric_reset')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      verifyNever(repository.disableBiometric);

      await tester.tap(find.byKey(const Key('profile_biometric_reset')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('profile_biometric_reset_confirm')),
      );
      await tester.pumpAndSettle();

      verify(repository.disableBiometric).called(1);
      verify(() => repository.setBiometricOfferDeclined(false)).called(1);
      expect(find.textContaining('Listo.'), findsOneWidget);
    });

    testWidgets('sin huella en el teléfono no se muestra en Perfil', (
      tester,
    ) async {
      authenticator.available = false;
      final viewModel = BiometricSettingsViewModel(
        GetBiometricStatusUseCase(repository, authenticator),
        ResetBiometricUseCase(repository),
      );
      addTearDown(viewModel.close);
      await viewModel.load();

      await tester.pumpWidget(
        app(
          BlocProvider.value(
            value: viewModel,
            child: const BiometricResetTile(),
          ),
        ),
      );

      expect(find.byKey(const Key('profile_biometric_reset')), findsNothing);
    });
  });
}
