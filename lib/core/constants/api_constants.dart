/// Configuración de la API del backend de SaborHub.
///
/// Por defecto la app usa el backend publicado en Railway, que trabaja con la
/// base de datos de Supabase. No se usa backend local.
///
/// Para apuntar a otro servidor (p. ej. uno de pruebas):
/// `flutter run --dart-define=API_BASE_URL=<url https del servidor>/api/v1`
abstract final class ApiConstants {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Backend en Railway (base de datos en Supabase).
  static const String cloudBaseUrl =
      'https://restaurantespambackend-production.up.railway.app/api/v1';

  static String get baseUrl => _override.isNotEmpty ? _override : cloudBaseUrl;

  // Railway (plan Serverless) apaga el servicio sin uso: la primera petición
  // puede tardar unos segundos mientras arranca.
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
