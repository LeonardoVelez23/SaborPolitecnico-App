import 'package:equatable/equatable.dart';

/// Error de negocio que `domain` y `presentation` pueden mostrar.
/// Dart puro: se puede usar desde `domain`.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

/// Datos de entrada inválidos detectados antes de llamar al servidor.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// El usuario no tiene permiso para esta acción o esta app.
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure(super.message);
}
