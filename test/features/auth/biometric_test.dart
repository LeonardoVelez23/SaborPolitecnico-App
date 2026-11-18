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
import 'package:sabor_politecnico/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/models/biometric_login_model.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/biometric_usecases.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/login_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/biometric_setting_tile.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/biometric_fakes.dart';
import '../../helpers/fake_token_storage.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource {}

class _MockRepository extends Mock implements AuthRepository {}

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
    late AuthRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      storage = FakeBiometricStorage();
      repository = AuthRepositoryImpl(remote, storage);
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

    test('activar pide la huella; desactivar no', () async {
      when(
        repository.enableBiometric,
      ).thenAnswer((_) async => const Success(null));
      when(
        repository.disableBiometric,
      ).thenAnswer((_) async => const Success(null));
      final useCase = SetBiometricLoginUseCase(repository, authenticator);

      await useCase(enabled: false, reason: 'r');
      expect(authenticator.reasons, isEmpty);

      await useCase(enabled: true, reason: 'Activa');
      expect(authenticator.reasons, ['Activa']);
      verify(repository.enableBiometric).called(1);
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
      session = SessionCubit(tokens);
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

    testWidgets('al abrir el login pide la huella sola una vez', (
      tester,
    ) async {
      when(
        repository.loginWithBiometric,
      ).thenAnswer((_) async => const Success(clienteSession));
      final viewModel = loginViewModel();
      addTearDown(viewModel.close);

      await tester.pumpWidget(
        app(BlocProvider.value(value: viewModel, child: const LoginView())),
      );
      // Como en la app: la huella se revisa ya abierta la pantalla.
      await viewModel.loadBiometric();
      await tester.pump();

      expect(authenticator.reasons, hasLength(1));
      expect(session.state, SessionStatus.authenticated);
      await session.end();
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

    testWidgets('Perfil activa el ingreso con huella', (tester) async {
      when(repository.hasBiometricCredential).thenAnswer((_) async => false);
      when(
        repository.enableBiometric,
      ).thenAnswer((_) async => const Success(null));
      final viewModel = BiometricSettingsViewModel(
        GetBiometricStatusUseCase(repository, authenticator),
        SetBiometricLoginUseCase(repository, authenticator),
      );
      addTearDown(viewModel.close);
      await viewModel.load();

      await tester.pumpWidget(
        app(
          BlocProvider.value(
            value: viewModel,
            child: const BiometricSettingTile(),
          ),
        ),
      );
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );

      await tester.tap(find.byKey(const Key('profile_biometric')));
      await tester.pumpAndSettle();

      expect(viewModel.state.enabled, isTrue);
      expect(
        find.text('Ingreso con huella o rostro activado.'),
        findsOneWidget,
      );
    });

    testWidgets('sin huella en el teléfono el interruptor está apagado', (
      tester,
    ) async {
      authenticator.available = false;
      final viewModel = BiometricSettingsViewModel(
        GetBiometricStatusUseCase(repository, authenticator),
        SetBiometricLoginUseCase(repository, authenticator),
      );
      addTearDown(viewModel.close);
      await viewModel.load();

      await tester.pumpWidget(
        app(
          BlocProvider.value(
            value: viewModel,
            child: const BiometricSettingTile(),
          ),
        ),
      );

      final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
      expect(tile.onChanged, isNull);
      expect(find.textContaining('Configura una huella'), findsOneWidget);
    });
  });
}
