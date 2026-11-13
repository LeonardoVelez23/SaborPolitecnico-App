import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/registration.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/register_usecase.dart';

import '../../../helpers/registration_fixtures.dart';

class _MockRepository extends Mock implements AuthRepository {}

void main() {
  late _MockRepository repository;
  late RegisterUseCase register;

  setUpAll(() => registerFallbackValue(registration()));

  setUp(() {
    repository = _MockRepository();
    register = RegisterUseCase(repository);
    when(
      () => repository.register(any()),
    ).thenAnswer((_) async => const Success(null));
  });

  test('limpia los datos y llama al repositorio', () async {
    final result = await register(
      registration(correo: '  Ana@ESPAM.edu.ec ', telefono: '   '),
    );

    expect(result, isA<Success<void>>());
    final enviado = verify(
      () => repository.register(captureAny()),
    ).captured.single;
    expect(enviado, registration(correo: 'ana@espam.edu.ec', telefono: null));
  });

  Future<void> expectValidation(Registration data, MessageCode code) async {
    final result = await register(data);
    expect(result, isA<Failed<void>>());
    final failure = (result as Failed).failure;
    expect(failure, isA<ValidationFailure>());
    expect(failure.code, code);
    verifyNever(() => repository.register(any()));
  }

  test('exige aceptar los términos', () async {
    await expectValidation(
      registration(aceptaTerminos: false),
      MessageCode.mustAcceptTerms,
    );
  });

  test('exige la versión de los términos', () async {
    await expectValidation(
      registration(versionLegal: null),
      MessageCode.mustAcceptTerms,
    );
  });

  test('aplica la política de contraseñas', () async {
    await expectValidation(
      registration(contrasenia: 'simple'),
      MessageCode.passwordPolicy,
    );
  });

  test('exige el tipo de cliente', () async {
    await expectValidation(
      registration(tipoCliente: null),
      MessageCode.chooseClientType,
    );
  });

  test('valida el correo', () async {
    await expectValidation(
      registration(correo: 'ana'),
      MessageCode.invalidEmail,
    );
  });
}
