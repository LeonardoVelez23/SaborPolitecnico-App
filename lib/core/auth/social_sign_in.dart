/// Proveedores con los que el cliente puede entrar además de la contraseña
/// (RF-49). En Android solo Google; Apple se agrega cuando se lance en iOS.
enum SocialProvider {
  google;

  /// Nombre que usa la API (`/auth/social/:proveedor`).
  String get api => name;

  static SocialProvider? fromApi(Object? value) =>
      SocialProvider.values.where((p) => p.api == value).firstOrNull;
}

/// Por qué no se pudo obtener la identidad del proveedor.
enum SocialSignInError {
  /// Sin conexión con Google o Firebase.
  network,

  /// El proveedor no está disponible o la app está mal configurada.
  unavailable,

  /// Cualquier otro fallo del proveedor.
  failed,
}

class SocialSignInException implements Exception {
  const SocialSignInException(this.error);

  final SocialSignInError error;

  @override
  String toString() => 'SocialSignInException(${error.name})';
}

/// Identidad del cliente con Google (y, más adelante, Apple) a través de
/// Firebase Authentication. Firebase solo identifica: la sesión de la app
/// sigue siendo el JWT del backend (DERCAS 13.5).
///
/// La implementación con Firebase está en `firebase_social_sign_in.dart`;
/// los tests usan un doble y nunca tocan Firebase.
abstract interface class SocialSignIn {
  /// Proveedores que se ofrecen en esta plataforma.
  List<SocialProvider> get providers;

  /// Abre la ventana del proveedor y devuelve el token de ID de Firebase, o
  /// `null` si el usuario la cerró. Lanza [SocialSignInException] si falla.
  Future<String?> signIn(SocialProvider provider);

  /// Token de ID vigente de quien entró con [signIn] (renovado si venció),
  /// o `null` si ya no hay sesión del proveedor.
  Future<String?> currentIdToken();

  /// Cierra la sesión en Firebase y en el proveedor, para que la próxima vez
  /// se pueda elegir otra cuenta. Nunca lanza.
  Future<void> signOut();
}

/// Sin Firebase (tests y plataformas sin soporte): no ofrece proveedores.
class NoopSocialSignIn implements SocialSignIn {
  const NoopSocialSignIn();

  @override
  List<SocialProvider> get providers => const [];

  @override
  Future<String?> signIn(SocialProvider provider) async => null;

  @override
  Future<String?> currentIdToken() async => null;

  @override
  Future<void> signOut() async {}
}
