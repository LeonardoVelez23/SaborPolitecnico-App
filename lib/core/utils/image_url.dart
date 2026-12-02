/// Normaliza y valida una URL pública de imagen de producto (`imagen_url`).
///
/// Tolera valores ausentes, `null`, tipos inesperados, cadenas vacías o
/// esquemas distintos de `http`/`https`, devolviendo `null` sin lanzar error.
String? parseImageUrl(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    return null;
  }
  return trimmed;
}
