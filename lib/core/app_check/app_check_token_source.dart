/// Token de Firebase App Check (RNF-24): prueba ante el backend que la
/// petición sale de la app original. La implementación con Firebase es
/// `FirebaseAppCheckTokenSource`; los tests usan [NoopAppCheckTokenSource].
abstract interface class AppCheckTokenSource {
  /// Token vigente, o `null` si no se pudo obtener. Nunca lanza.
  Future<String?> token();
}

/// Sin App Check: las peticiones van sin la cabecera.
class NoopAppCheckTokenSource implements AppCheckTokenSource {
  const NoopAppCheckTokenSource();

  @override
  Future<String?> token() async => null;
}
