/// Lectura del GPS con su precisión, en metros. Dart puro.
class GeoReading {
  const GeoReading(this.latitude, this.longitude, this.accuracy);

  final double latitude;
  final double longitude;

  /// Radio de error estimado, en metros.
  final double accuracy;
}

/// Fuente de lecturas de ubicación del teléfono (abstracción del plugin para
/// que [DeviceLocationProvider] no dependa de `geolocator` y se pruebe).
abstract interface class PositionSource {
  Future<bool> isServiceEnabled();

  /// Pide el permiso si hace falta (sin insistir). `true` si quedó concedido,
  /// precisa o aproximada.
  Future<bool> ensurePermission();

  /// `true` si ya se tiene el permiso (sin preguntar).
  Future<bool> hasPermission();

  /// Última posición conocida, si existe.
  Future<GeoReading?> lastKnown();

  /// Lectura aproximada rápida, o `null` si no llega en [timeLimit].
  Future<GeoReading?> approximate(Duration timeLimit);

  /// Lecturas de alta precisión; quien escucha debe cancelar al terminar.
  Stream<GeoReading> preciseStream();

  /// iOS: el usuario concedió solo ubicación aproximada.
  Future<bool> isReducedAccuracy();

  /// iOS: pide precisión completa temporal (no hace nada en Android).
  Future<void> requestFullAccuracy();
}
