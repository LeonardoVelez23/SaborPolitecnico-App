import 'dart:io' show Platform;

/// Configuración de la API de `logrod_backend`.
///
/// Por ahora se trabaja con el backend **local** (`npm run dev`, puerto 3000):
/// - Emulador Android: `http://10.0.2.2:3000/api/v1` (10.0.2.2 es el PC).
/// - Simulador iOS: `http://localhost:3000/api/v1`.
/// - Celular físico: pasar la IP del PC en la red Wi-Fi:
///   `flutter run --dart-define=API_BASE_URL=http://192.168.1.50:3000/api/v1`
///
/// Cuando el backend se publique, compilar con
/// `--dart-define=API_BASE_URL=<url https del servidor>/api/v1`.
abstract final class ApiConstants {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static const int localPort = 3000;

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    return 'http://$host:$localPort/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
