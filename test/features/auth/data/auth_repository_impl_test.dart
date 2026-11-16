import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/models/login_response_model.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/auth_repository_impl.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/biometric_fakes.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late AuthRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = AuthRepositoryImpl(remote, FakeBiometricStorage());
  });

  void stubLogin(Future<LoginResponseModel> Function() answer) => when(
    () => remote.login(
      identifier: any(named: 'identifier'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) => answer());

  test('éxito devuelve la sesión', () async {
    stubLogin(() async => LoginResponseModel.fromJson(loginResponseJson()));

    final result = await repository.login(identifier: 'ana', password: 'x');

    expect(result, isA<Success<dynamic>>());
    expect((result as Success).value, clienteSession);
  });

  test('401 se convierte en UnauthorizedFailure', () async {
    stubLogin(
      () async => throw const UnauthorizedException('Credenciales inválidas'),
    );

    final result = await repository.login(identifier: 'ana', password: 'x');

    expect(
      (result as Failed).failure,
      const UnauthorizedFailure('Credenciales inválidas'),
    );
  });

  test('sin red se convierte en NetworkFailure', () async {
    stubLogin(() async => throw const NetworkException());

    final result = await repository.login(identifier: 'ana', password: 'x');

    expect((result as Failed).failure, isA<NetworkFailure>());
  });
}
