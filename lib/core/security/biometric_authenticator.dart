/// Resultado de pedir la huella o el rostro. Dart puro (lo usa `domain`);
/// la implementación está en `local_biometric_authenticator.dart`.
enum BiometricCheck { success, cancelled, unavailable, failed }

/// Verificación con la huella o el rostro del teléfono. La biometría nunca
/// sale del dispositivo: el sistema operativo solo responde si coincide.
abstract interface class BiometricAuthenticator {
  /// El teléfono tiene huella o rostro registrados y los puede usar la app.
  Future<bool> isAvailable();

  /// El teléfono usa el rostro (Face ID): la app muestra el ícono de rostro
  /// en vez del de huella (UX-13).
  Future<bool> usesFace();

  /// Muestra el diálogo del sistema con [reason] (texto ya traducido).
  Future<BiometricCheck> authenticate(String reason);
}
