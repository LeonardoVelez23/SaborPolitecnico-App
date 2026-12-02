import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/features/auth/data/models/login_response_model.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';

import '../../../helpers/auth_fixtures.dart';

void main() {
  test('convierte la respuesta del backend en AuthSession', () {
    final model = LoginResponseModel.fromJson(loginResponseJson());

    expect(model.toEntity(), clienteSession);
  });

  test('un rol desconocido se trata como empleado', () {
    final json = loginResponseJson();
    (json['user'] as Map<String, dynamic>)['rol'] = 'bodeguero';

    final session = LoginResponseModel.fromJson(json).toEntity();

    expect(session.user.rol, UserRole.empleado);
  });

  test('sin token lanza ServerException', () {
    final json = loginResponseJson()..remove('token');

    expect(
      () => LoginResponseModel.fromJson(json),
      throwsA(isA<ServerException>()),
    );
  });

  test('cuerpo que no es un objeto lanza ServerException', () {
    expect(
      () => LoginResponseModel.fromJson('html de error'),
      throwsA(isA<ServerException>()),
    );
  });
}
