/// Fichas de la app en las tiendas (RF-52).
abstract final class StoreLinks {
  static const String androidPackage = 'app.saborhub.com';

  static final Uri playStore = Uri.parse(
    'https://play.google.com/store/apps/details?id=$androidPackage',
  );

  /// Ficha de la App Store. Vacía mientras la app sea solo para Android:
  /// sin ella, la pantalla de actualizar no muestra el botón en iOS.
  /// Formato: `https://apps.apple.com/app/id<número>`.
  static const String appStore = '';
}
