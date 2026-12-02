import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

void main() {
  test('cada excepción se convierte en su Failure', () {
    expect(
      const ServerException('x', statusCode: 400).toFailure(),
      const ServerFailure('x', statusCode: 400),
    );
    expect(
      const ServerException.of(MessageCode.unexpected).toFailure(),
      const ServerFailure('', code: MessageCode.unexpected),
    );
    expect(
      const NetworkException().toFailure(),
      const NetworkFailure('', code: MessageCode.network),
    );
    expect(
      const UnauthorizedException('z').toFailure(),
      const UnauthorizedFailure('z'),
    );
    expect(
      const UnauthorizedException().toFailure(),
      const UnauthorizedFailure('', code: MessageCode.sessionExpired),
    );
  });
}
