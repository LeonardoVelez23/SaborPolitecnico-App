import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

/// Convierte una excepción de `data` en un `Failure` para `domain`.
extension AppExceptionMapper on AppException {
  Failure toFailure() => switch (this) {
    ServerException(
      :final message,
      :final statusCode,
      :final apiCode,
      :final code,
    ) =>
      ServerFailure(
        message,
        statusCode: statusCode,
        apiCode: apiCode,
        code: code,
      ),
    NetworkException(:final message, :final code) => NetworkFailure(
      message,
      code: code,
    ),
    UnauthorizedException(:final message, :final code) => UnauthorizedFailure(
      message,
      code: code,
    ),
  };
}
