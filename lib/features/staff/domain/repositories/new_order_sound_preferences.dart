/// Preferencia local del sonido de pedidos nuevos (RF-101).
abstract interface class NewOrderSoundPreferences {
  /// Activado por defecto.
  Future<bool> isEnabled();

  Future<void> setEnabled({required bool enabled});
}
