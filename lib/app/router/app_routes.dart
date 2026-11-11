/// Rutas de la app.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String menu = '/menu';

  /// Rutas accesibles sin sesión (aquí irán registro y recuperación).
  static const Set<String> public = {login};
}
