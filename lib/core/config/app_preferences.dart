import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Preferencias locales del dispositivo que no son de la cuenta.
abstract interface class AppPreferences {
  /// Si el cliente permite enviar reportes de fallos (RN-37). Por defecto sí.
  Future<bool> readCrashReportsEnabled();
  Future<void> saveCrashReportsEnabled({required bool enabled});

  /// Última compilación recomendada cuyo aviso se cerró (0: ninguna).
  Future<int> readDismissedRecommendedBuild();
  Future<void> saveDismissedRecommendedBuild(int build);

  /// Si el cliente quiere los avisos de sus pedidos (RF-47). Por defecto sí;
  /// además hace falta el permiso del sistema.
  Future<bool> readPushEnabled();
  Future<void> savePushEnabled({required bool enabled});

  /// Si ya se le explicó y pidió el permiso de notificaciones: no se insiste.
  Future<bool> readPushPrompted();
  Future<void> savePushPrompted();
}

/// En el almacenamiento seguro del sistema. Si falla al leer, usa el valor
/// por defecto: una preferencia nunca impide usar la app.
class SecureAppPreferences implements AppPreferences {
  SecureAppPreferences(this._storage);

  static const _crashReportsKey = 'pref_crash_reports';
  static const _dismissedUpdateKey = 'pref_dismissed_recommended_build';
  static const _pushEnabledKey = 'pref_push_enabled';
  static const _pushPromptedKey = 'pref_push_prompted';

  final FlutterSecureStorage _storage;

  @override
  Future<bool> readCrashReportsEnabled() async =>
      await _read(_crashReportsKey) != 'false';

  @override
  Future<void> saveCrashReportsEnabled({required bool enabled}) =>
      _write(_crashReportsKey, '$enabled');

  @override
  Future<int> readDismissedRecommendedBuild() async =>
      int.tryParse(await _read(_dismissedUpdateKey) ?? '') ?? 0;

  @override
  Future<void> saveDismissedRecommendedBuild(int build) =>
      _write(_dismissedUpdateKey, '$build');

  @override
  Future<bool> readPushEnabled() async =>
      await _read(_pushEnabledKey) != 'false';

  @override
  Future<void> savePushEnabled({required bool enabled}) =>
      _write(_pushEnabledKey, '$enabled');

  @override
  Future<bool> readPushPrompted() async =>
      await _read(_pushPromptedKey) == 'true';

  @override
  Future<void> savePushPrompted() => _write(_pushPromptedKey, 'true');

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } on Object catch (error) {
      debugPrint('Preferencias: $error');
      return null;
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on Object catch (error) {
      debugPrint('Preferencias: $error');
    }
  }
}

/// En memoria (tests).
class MemoryAppPreferences implements AppPreferences {
  MemoryAppPreferences({
    this.crashReports = true,
    this.dismissedBuild = 0,
    this.pushEnabled = true,
    this.pushPrompted = false,
  });

  bool crashReports;
  int dismissedBuild;
  bool pushEnabled;
  bool pushPrompted;

  @override
  Future<bool> readCrashReportsEnabled() async => crashReports;

  @override
  Future<void> saveCrashReportsEnabled({required bool enabled}) async =>
      crashReports = enabled;

  @override
  Future<int> readDismissedRecommendedBuild() async => dismissedBuild;

  @override
  Future<void> saveDismissedRecommendedBuild(int build) async =>
      dismissedBuild = build;

  @override
  Future<bool> readPushEnabled() async => pushEnabled;

  @override
  Future<void> savePushEnabled({required bool enabled}) async =>
      pushEnabled = enabled;

  @override
  Future<bool> readPushPrompted() async => pushPrompted;

  @override
  Future<void> savePushPrompted() async => pushPrompted = true;
}
