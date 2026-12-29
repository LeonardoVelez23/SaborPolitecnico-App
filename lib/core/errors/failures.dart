import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';

/// Error de negocio que `domain` y `presentation` pueden mostrar.
/// Dart puro: se puede usar desde `domain`.
///
/// Si lo generó la app, trae [code] y la vista lo traduce; si viene del
/// backend, [message] es su texto (en español) y [code] es null.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.code});

  final String message;
  final MessageCode? code;

  @override
  List<Object?> get props => [message, code];
}

final class ServerFailure extends Failure {
  const ServerFailure(
    super.message, {
    this.statusCode,
    this.apiCode,
    super.code,
  });

  final int? statusCode;

  /// Código estable del servidor (`codigo`), si llegó en la respuesta.
  final String? apiCode;

  @override
  List<Object?> get props => [message, code, statusCode, apiCode];
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code});
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message, {super.code});
}

/// Datos de entrada inválidos detectados antes de llamar al servidor.
final class ValidationFailure extends Failure {
  ValidationFailure(MessageCode code) : super(code.name, code: code);
}

/// El usuario no tiene permiso para esta acción o esta app.
final class ForbiddenFailure extends Failure {
  ForbiddenFailure(MessageCode code) : super(code.name, code: code);
}

/// Aviso de la app que se muestra como error (p. ej. la cuenta se creó pero
/// no se pudo iniciar sesión).
final class AppFailure extends Failure {
  AppFailure(MessageCode code) : super(code.name, code: code);
}
