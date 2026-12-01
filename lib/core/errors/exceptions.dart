import 'package:sabor_politecnico/core/errors/message_code.dart';

/// Excepciones de la capa `data`. Nunca deben llegar a `presentation`:
/// los repositorios las convierten en `Failure` (ver `exception_mapper.dart`).
///
/// [message] es el texto del backend; si lo genera la app, va en [code].
sealed class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final MessageCode? code;

  @override
  String toString() => '$runtimeType: ${code?.name ?? message}';
}

/// El servidor respondió con error (4xx/5xx) o con `success: false`.
final class ServerException extends AppException {
  const ServerException(
    super.message, {
    this.statusCode,
    super.code,
    this.apiCode,
    this.details,
  });

  /// Error sin mensaje del servidor (o respuesta que no se pudo leer).
  const ServerException.of(MessageCode code, {this.statusCode})
    : apiCode = null,
      details = null,
      super('', code: code);

  final int? statusCode;

  /// Identificador estable del error que envía el backend (`codigo`), p. ej.
  /// `completar_registro`; la app reacciona a él sin depender del texto.
  final String? apiCode;

  /// Datos que acompañan al error (`data` de la respuesta), p. ej. el correo
  /// en `vincular_cuenta`.
  final Map<String, dynamic>? details;
}

/// Sin conexión, tiempo de espera agotado o servidor inalcanzable.
final class NetworkException extends AppException {
  const NetworkException() : super('', code: MessageCode.network);
}

/// Respuesta 401: token ausente, inválido o vencido, o credenciales
/// inválidas (con el mensaje del servidor).
final class UnauthorizedException extends AppException {
  const UnauthorizedException([String? message])
    : super(
        message ?? '',
        code: message == null ? MessageCode.sessionExpired : null,
      );
}
