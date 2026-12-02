/// Configuración del mapa de locales (OpenStreetMap por defecto).
///
/// La URL de teselas se cambia aquí (o con `--dart-define=MAP_TILE_URL=...`,
/// p. ej. para pasar a MapTiler) sin tocar la pantalla del mapa.
abstract final class MapConstants {
  static const String _override = String.fromEnvironment('MAP_TILE_URL');

  /// Teselas estándar de OpenStreetMap.
  static const String defaultTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Plantilla activa de URL de teselas (`{z}`, `{x}`, `{y}`).
  static String get tileUrl =>
      _override.isNotEmpty ? _override : defaultTileUrl;

  /// Identificador de la app enviado en el `User-Agent` a los servidores OSM.
  static const String userAgentPackageName = 'app.saborhub.com';

  /// Texto de atribución visible sobre el mapa.
  static const String attributionText = '© OpenStreetMap';

  /// Enlace a los derechos de autor y licencia de las teselas.
  static final Uri attributionUri = Uri.parse(
    'https://www.openstreetmap.org/copyright',
  );

  /// Punto de respaldo (Calceta, Manabí) si ninguna sucursal tiene coordenadas.
  static const double fallbackLatitude = -0.8460;
  static const double fallbackLongitude = -80.1650;

  static const double defaultZoom = 15;
  static const double fitMaxZoom = 16;
  static const double minZoom = 3;
  static const double maxZoom = 19;

  /// Zoom a partir del cual se muestran todas las etiquetas de nombres sobre el mapa.
  static const double labelZoomThreshold = 15;

  /// Tamaño de celda (en píxeles) para agrupar marcadores cercanos al alejar.
  static const double clusterCellSizePx = 56;

  /// Zoom a partir del cual no se agrupan marcadores.
  static const double clusterDisableZoom = 15;

  /// Límite del caché local de teselas de `flutter_map` (50 MB).
  /// Solo guarda teselas ya vistas, respetando las cabeceras HTTP y la política
  /// de OpenStreetMap (sin descargas anticipadas).
  static const int tileCacheMaxBytes = 50 * 1024 * 1024;
}
