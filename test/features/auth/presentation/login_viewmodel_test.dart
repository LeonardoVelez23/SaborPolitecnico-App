import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/biometric_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/biometric_fakes.dart';
import '../../../helpers/fake_session_controller.dart';
import '../../../helpers/fake_token_storage.dart';

class _MockLoginUseCase extends Mock implements LoginUseCase {}

class _MockRepository extends Mock implements BiometricRepository {}

void main() {
  late _MockLoginUseCase login;
  late FakeTokenStorage storage;
  late SessionCubit session;

  setUp(() {
    login = _MockLoginUseCase();
    storage = FakeTokenStorage();
    session = createTestSessionCubit(storage);
  });

  tearDown(() => session.close());

  void stubResult(Result<AuthSession> result) => when(
    () => login(
      identifier: any(named: 'identifier'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => result);

  blocTest<LoginViewModel, LoginState>(
    'éxito guarda el token e inicia la sesión',
    setUp: () => stubResult(const Success(clienteSession)),
    build: () =>
        loginViewModelWithoutBiometric(login, session, _MockRepository()),
    act: (vm) => vm.submit(identifier: 'ana', password: 'x'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success),
    ],
    verify: (_) {
      expect(storage.token, 'jwt-cliente');
      expect(session.state, SessionStatus.authenticated);
    },
  );

  blocTest<LoginViewModel, LoginState>(
    'error muestra el mensaje y no inicia sesión',
    setUp: () =>
        stubResult(const Failed(UnauthorizedFailure('Credenciales inválidas'))),
    build: () =>
        loginViewModelWithoutBiometric(login, session, _MockRepository()),
    act: (vm) => vm.submit(identifier: 'ana', password: 'mala'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        error: UnauthorizedFailure('Credenciales inválidas'),
      ),
    ],
    verify: (_) => expect(storage.token, isNull),
  );

  blocTest<LoginViewModel, LoginState>(
    'un nuevo intento limpia el error anterior',
    setUp: () => stubResult(const Success(clienteSession)),
    build: () =>
        loginViewModelWithoutBiometric(login, session, _MockRepository()),
    seed: () => const LoginState(
      status: LoginStatus.failure,
      error: UnauthorizedFailure('Credenciales inválidas'),
    ),
    act: (vm) => vm.submit(identifier: 'ana', password: 'x'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success),
    ],
  );

  blocTest<LoginViewModel, LoginState>(
    'al corregir lo escrito se quita el error',
    build: () =>
        loginViewModelWithoutBiometric(login, session, _MockRepository()),
    seed: () => const LoginState(
      status: LoginStatus.failure,
      error: UnauthorizedFailure('Credenciales inválidas'),
    ),
    act: (vm) => vm
      ..clearError()
      ..clearError(),
    expect: () => const [LoginState()],
  );

  blocTest<LoginViewModel, LoginState>(
    'mientras carga no quita nada',
    build: () =>
        loginViewModelWithoutBiometric(login, session, _MockRepository()),
    seed: () => const LoginState(status: LoginStatus.loading),
    act: (vm) => vm.clearError(),
    expect: () => const <LoginState>[],
  );
}
