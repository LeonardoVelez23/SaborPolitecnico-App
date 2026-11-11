import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

void main() {
  test('cada excepción se convierte en su Failure', () {
    expect(
      const ServerException('x', statusCode: 400).toFailure(),
      const ServerFailure('x', statusCode: 400),
    );
    expect(const NetworkException('y').toFailure(), const NetworkFailure('y'));
    expect(
      const UnauthorizedException('z').toFailure(),
      const UnauthorizedFailure('z'),
    );
  });
}
