import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';

import '../../../helpers/auth_fixtures.dart';

class _MockRepository extends Mock implements AuthRepository {}

void main() {
  late _MockRepository repository;
  late LoginUseCase login;

  setUp(() {
    repository = _MockRepository();
    login = LoginUseCase(repository);
  });

  void stubResult(Result<AuthSession> result) => when(
    () => repository.login(
      identifier: any(named: 'identifier'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => result);

  test('campos vacíos fallan sin llamar al servidor', () async {
    final result = await login(identifier: '   ', password: '');

    expect((result as Failed).failure, isA<ValidationFailure>());
    verifyZeroInteractions(repository);
  });

  test('envía el identificador sin espacios', () async {
    stubResult(const Success(clienteSession));

    await login(identifier: '  ana.mera@espam.edu.ec ', password: 'Clave#123');

    verify(
      () => repository.login(
        identifier: 'ana.mera@espam.edu.ec',
        password: 'Clave#123',
      ),
    ).called(1);
  });

  test('un cliente inicia sesión', () async {
    stubResult(const Success(clienteSession));

    final result = await login(identifier: 'ana', password: 'x');

    expect((result as Success).value, clienteSession);
  });

  for (final rol in UserRole.values.where((r) => r != UserRole.cliente)) {
    test('el rol ${rol.name} no puede usar la app', () async {
      stubResult(Success(sessionWithRole(rol)));

      final result = await login(identifier: 'luis', password: 'x');

      expect(
        (result as Failed).failure,
        ForbiddenFailure(MessageCode.staffNotAllowed),
      );
    });
  }

  test('propaga el Failure del repositorio', () async {
    stubResult(const Failed(UnauthorizedFailure('Credenciales inválidas')));

    final result = await login(identifier: 'ana', password: 'mala');

    expect(
      (result as Failed).failure,
      const UnauthorizedFailure('Credenciales inválidas'),
    );
  });
}
