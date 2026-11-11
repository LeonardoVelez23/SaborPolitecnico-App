/// Configuración de la API de `logrod_backend`.
///
/// La URL base se puede sobrescribir al compilar:
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1`
abstract final class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        'https://restaurantespambackend-production.up.railway.app/api/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
