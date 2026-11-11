/// Excepciones de la capa `data`. Nunca deben llegar a `presentation`:
/// los repositorios las convierten en `Failure` (ver `exception_mapper.dart`).
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// El servidor respondió con error (4xx/5xx) o con `success: false`.
final class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});

  final int? statusCode;
}

/// Sin conexión, tiempo de espera agotado o servidor inalcanzable.
final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Sin conexión. Revisa tu internet e inténtalo de nuevo.',
  ]);
}

/// Respuesta 401: token ausente, inválido o vencido, o credenciales inválidas.
final class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Tu sesión expiró. Inicia sesión nuevamente.',
  ]);
}
