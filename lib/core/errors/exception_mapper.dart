import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

/// Convierte una excepción de `data` en un `Failure` para `domain`.
extension AppExceptionMapper on AppException {
  Failure toFailure() => switch (this) {
    ServerException(:final message, :final statusCode) => ServerFailure(
      message,
      statusCode: statusCode,
    ),
    NetworkException(:final message) => NetworkFailure(message),
    UnauthorizedException(:final message) => UnauthorizedFailure(message),
  };
}
