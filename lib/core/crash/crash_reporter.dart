import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sabor_politecnico/core/crash/crash_preferences.dart';

/// Reporte de fallos (RNF-23, RN-37). Nunca recibe datos personales: ni el
/// id del cliente, ni nombres, ni correos; solo errores y claves técnicas.
abstract interface class CrashReporter {
  Future<void> setCollectionEnabled({required bool enabled});

  /// Clave técnica que acompaña a los reportes (p. ej. la ruta actual).
  Future<void> setKey(String key, Object value);

  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  });

  Future<void> recordFlutterError(FlutterErrorDetails details);
}

/// No envía nada (tests y depuración sin Firebase).
class NoopCrashReporter implements CrashReporter {
  const NoopCrashReporter();

  @override
  Future<void> setCollectionEnabled({required bool enabled}) async {}

  @override
  Future<void> setKey(String key, Object value) async {}

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async {}

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {}
}

/// Claves de los reportes.
abstract final class CrashKeys {
  static const String route = 'ruta';
  static const String branch = 'sucursal_id';
}

/// Envía a [reporter] los errores no controlados de Flutter y de la
/// plataforma. En depuración también se muestran en la consola.
void installCrashHandlers(CrashReporter reporter) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    previous?.call(details);
    unawaited(reporter.recordFlutterError(details));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(reporter.recordError(error, stack, fatal: true));
    return true;
  };
}

/// Lee la preferencia del cliente y activa o no la recolección. En
/// depuración nunca se envía nada (RN-37).
class CrashReportingSettings {
  CrashReportingSettings(this._reporter, this._preferences);

  final CrashReporter _reporter;
  final CrashPreferences _preferences;

  Future<bool> isEnabled() => _preferences.readCrashReportsEnabled();

  /// Aplica la preferencia guardada al arrancar.
  Future<void> apply() async =>
      _reporter.setCollectionEnabled(enabled: !kDebugMode && await isEnabled());

  Future<void> setEnabled({required bool enabled}) async {
    await _preferences.saveCrashReportsEnabled(enabled: enabled);
    await _reporter.setCollectionEnabled(enabled: !kDebugMode && enabled);
  }
}
