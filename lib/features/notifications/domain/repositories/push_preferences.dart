/// Preferencias de los avisos guardadas en el dispositivo.
abstract interface class PushPreferences {
  /// Si el cliente quiere los avisos (por defecto sí).
  Future<bool> readEnabled();
  Future<void> saveEnabled({required bool enabled});

  /// Si ya se explicó y pidió el permiso del sistema (no se insiste).
  Future<bool> readPrompted();
  Future<void> savePrompted();
}
