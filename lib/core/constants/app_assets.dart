/// Rutas de los assets. No usar strings sueltos en las vistas.
abstract final class AppAssets {
  static const String logo = 'assets/logo/SP_logo.jpg';

  /// Logo "G" oficial de Google para "Continuar con Google" (pautas de
  /// marca de Google: colores sin cambiar, sobre fondo claro u oscuro).
  static const String googleLogo = 'assets/icons/google_g.svg';

  /// Carpeta de las fotos de producto. El backend no envía URLs, solo el
  /// nombre del archivo (`imagen_codigo`, p. ej. `bandeja_paisa`).
  static const String productosDir = 'assets/images/productos';

  /// Ruta del asset de un producto a partir de su `imagen_codigo`, o `null`
  /// si el producto no tiene imagen o el código no es válido. Si el archivo
  /// no existe en la app, la vista debe mostrar un placeholder
  /// (`Image.asset(..., errorBuilder: ...)`).
  static String? producto(String? imagenCodigo) {
    final codigo = imagenCodigo?.trim();
    if (codigo == null || !_imagenCodigo.hasMatch(codigo)) return null;
    return '$productosDir/$codigo.webp';
  }

  // Mismo formato que valida el backend.
  static final RegExp _imagenCodigo = RegExp(r'^[a-z0-9_]{1,60}$');
}
