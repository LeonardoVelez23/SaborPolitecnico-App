import 'package:sabor_politecnico/core/config/key_value_store.dart';

/// Preferencia local de envío de reportes de fallos (RN-37).
abstract interface class CrashPreferences {
  /// Si el cliente permite enviar reportes de fallos. Por defecto sí.
  Future<bool> readCrashReportsEnabled();
  Future<void> saveCrashReportsEnabled({required bool enabled});
}

/// Implementación sobre [KeyValueStore].
class StoreCrashPreferences implements CrashPreferences {
  const StoreCrashPreferences(this._store);

  static const _crashReportsKey = 'pref_crash_reports';

  final KeyValueStore _store;

  @override
  Future<bool> readCrashReportsEnabled() async =>
      await _store.read(_crashReportsKey) != 'false';

  @override
  Future<void> saveCrashReportsEnabled({required bool enabled}) =>
      _store.write(_crashReportsKey, '$enabled');
}
