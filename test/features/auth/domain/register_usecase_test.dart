import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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

  Future<void> expectValidation(Registration data, String fragment) async {
    final result = await register(data);
    expect(result, isA<Failed<void>>());
    final failure = (result as Failed).failure;
    expect(failure, isA<ValidationFailure>());
    expect(failure.message, contains(fragment));
    verifyNever(() => repository.register(any()));
  }

  test('exige aceptar los términos', () async {
    await expectValidation(registration(aceptaTerminos: false), 'aceptar');
  });

  test('exige la versión de los términos', () async {
    await expectValidation(registration(versionLegal: null), 'aceptar');
  });

  test('aplica la política de contraseñas', () async {
    await expectValidation(registration(contrasenia: 'simple'), '8 caracteres');
  });

  test('exige el tipo de cliente', () async {
    await expectValidation(registration(tipoCliente: null), 'tipo de cliente');
  });

  test('valida el correo', () async {
    await expectValidation(registration(correo: 'ana'), 'correo');
  });
}
