/// Punto en la Tierra, en grados. Dart puro (lo usa `domain`).
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}

/// Ubicación del teléfono (aproximada al inicio y luego afinada), solo mientras se usa la app. La
/// implementación está en `device_location_provider.dart`.
///
/// La ubicación se usa en el teléfono y nunca se envía ni se guarda.
abstract interface class LocationProvider {
  /// Pide el permiso si hace falta (sin insistir si se negó para siempre)
  /// y devuelve la posición, o `null` si no hay permiso, servicio o señal.
  Future<GeoPoint?> currentPosition();

  /// Lecturas cada vez más precisas tras [currentPosition]; termina solas
  /// (buena precisión o tiempo agotado) y deja de usar el GPS. Vacío sin
  /// permiso ni señal.
  Stream<GeoPoint> refinedPositions();
}
