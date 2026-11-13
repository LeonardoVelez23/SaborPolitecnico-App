import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/tipo_cliente.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/get_legal_version_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/register_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_viewmodel.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/fake_token_storage.dart';
import '../../../helpers/registration_fixtures.dart';

class _MockRegister extends Mock implements RegisterUseCase {}

class _MockLegalVersion extends Mock implements GetLegalVersionUseCase {}

class _MockLogin extends Mock implements LoginUseCase {}

void main() {
  late _MockRegister register;
  late _MockLegalVersion legalVersion;
  late _MockLogin login;
  late FakeTokenStorage storage;
  late SessionCubit session;

  setUpAll(() => registerFallbackValue(registration()));

  setUp(() {
    register = _MockRegister();
    legalVersion = _MockLegalVersion();
    login = _MockLogin();
    storage = FakeTokenStorage();
    session = SessionCubit(storage);
    when(
      () => legalVersion(),
    ).thenAnswer((_) async => const Success('2026-11-13'));
  });

  tearDown(() => session.close());

  RegisterViewModel build() =>
      RegisterViewModel(register, legalVersion, login, session);

  void stubLogin(Result<AuthSession> result) => when(
    () => login(
      identifier: any(named: 'identifier'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => result);

  Future<void> submit(RegisterViewModel vm) => vm.submit(
    identificacion: '1312345678',
    nombres: 'Ana',
    apellidos: 'Mera',
    correo: 'Ana@espam.edu.ec',
    telefono: '',
    contrasenia: 'Segura#2026',
  );

  blocTest<RegisterViewModel, RegisterState>(
    'carga la versión de los términos',
    build: build,
    act: (vm) => vm.loadLegalVersion(),
    expect: () => [
      const RegisterState(),
      const RegisterState(
        legalStatus: LegalVersionStatus.ready,
        legalVersion: '2026-11-13',
      ),
    ],
  );

  test('al registrarse envía la versión aceptada e inicia sesión', () async {
    when(() => register(any())).thenAnswer((_) async => const Success(null));
    stubLogin(const Success(clienteSession));
    final vm = build();
    await vm.loadLegalVersion();
    vm
      ..selectTipoCliente(TipoCliente.docente)
      ..setAcceptedTerms(accepted: true);

    await submit(vm);

    final enviado = verify(() => register(captureAny())).captured.single;
    expect(enviado.versionLegal, '2026-11-13');
    expect(enviado.aceptaTerminos, isTrue);
    expect(enviado.tipoCliente, TipoCliente.docente);
    verify(
      () => login(identifier: 'ana@espam.edu.ec', password: 'Segura#2026'),
    );
    expect(vm.state.status, RegisterStatus.success);
    expect(storage.token, clienteSession.token);
    expect(session.state, SessionStatus.authenticated);
    await vm.close();
  });

  test('si el registro falla muestra el mensaje y no inicia sesión', () async {
    when(() => register(any())).thenAnswer(
      (_) async => const Failed(
        ServerFailure(
          'Ya existe un cliente con esa identificación o correo electrónico',
        ),
      ),
    );
    final vm = build();

    await submit(vm);

    expect(vm.state.status, RegisterStatus.failure);
    expect(vm.state.error?.message, contains('Ya existe'));
    verifyNever(
      () => login(
        identifier: any(named: 'identifier'),
        password: any(named: 'password'),
      ),
    );
    await vm.close();
  });

  test('si los términos cambiaron, quita la aceptación y recarga', () async {
    when(() => register(any())).thenAnswer(
      (_) async => const Failed(
        ServerFailure(
          'Los términos y condiciones se actualizaron. Revísalos y acéptalos '
          'de nuevo.',
        ),
      ),
    );
    final vm = build();
    await vm.loadLegalVersion();
    vm.setAcceptedTerms(accepted: true);
    when(
      () => legalVersion(),
    ).thenAnswer((_) async => const Success('2026-12-01'));

    await submit(vm);

    expect(vm.state.acceptedTerms, isFalse);
    expect(vm.state.legalVersion, '2026-12-01');
    expect(vm.state.error?.message, contains('se actualizaron'));
    await vm.close();
  });

  test('cuenta creada pero login fallido: pide iniciar sesión', () async {
    when(() => register(any())).thenAnswer((_) async => const Success(null));
    stubLogin(const Failed(NetworkFailure('Sin conexión')));
    final vm = build();

    await submit(vm);

    expect(vm.state.status, RegisterStatus.failure);
    expect(vm.state.error?.code, MessageCode.accountCreatedLoginManually);
    expect(session.state, isNot(SessionStatus.authenticated));
    await vm.close();
  });
}
