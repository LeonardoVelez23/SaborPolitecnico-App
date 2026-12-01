import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sabor_politecnico/core/config/app_config.dart';
import 'package:sabor_politecnico/core/config/remote_config_keys.dart';
import 'package:sabor_politecnico/core/config/remote_settings.dart';

/// Fuente de valores remotos (Firebase Remote Config en la app, un doble en
/// los tests).
abstract interface class RemoteValues {
  /// Prepara los valores por defecto y la configuración de lectura.
  Future<void> initialize();

  /// Descarga y activa la configuración publicada.
  Future<void> fetchAndActivate();

  int getInt(String key);
  bool getBool(String key);
  String getString(String key);
}

/// [AppConfig] sobre [RemoteValues]: lee al arrancar con un límite de
/// [timeout] y, si falla o tarda, sigue con lo último activado o con los
/// valores por defecto, sin bloquear el arranque (RN-35, CA-51).
class RemoteAppConfig implements AppConfig {
  RemoteAppConfig(
    this._values, {
    required Future<int> Function() installedBuild,
    TargetPlatform? platform,
    this.timeout = const Duration(seconds: 3),
  }) : _readInstalledBuild = installedBuild,
       _platform = platform ?? defaultTargetPlatform;

  final RemoteValues _values;
  final Future<int> Function() _readInstalledBuild;
  final TargetPlatform _platform;
  final Duration timeout;

  RemoteSettings _settings = RemoteSettings.defaults;
  int _installedBuild = 0;

  @override
  RemoteSettings get settings => _settings;

  @override
  int get installedBuild => _installedBuild;

  @override
  Future<void> load() async {
    _installedBuild = await _guard(_readInstalledBuild, 0);
    final ready = await _guard(() async {
      await _values.initialize();
      return true;
    }, false);
    if (!ready) return;
    // Sin conexión o lento: se usa lo último activado (o lo por defecto).
    await _guard(_values.fetchAndActivate, null);
    _settings = _guard.sync(_read, RemoteSettings.defaults);
  }

  RemoteSettings _read() {
    final ios = _platform == TargetPlatform.iOS;
    return RemoteSettings(
      minimumBuild: _values.getInt(
        ios ? RemoteConfigKeys.minimumIos : RemoteConfigKeys.minimumAndroid,
      ),
      recommendedBuild: _values.getInt(
        ios
            ? RemoteConfigKeys.recommendedIos
            : RemoteConfigKeys.recommendedAndroid,
      ),
      cardPaymentEnabled: _values.getBool(RemoteConfigKeys.cardPayment),
      noticeActive: _values.getBool(RemoteConfigKeys.noticeActive),
      noticeText: _values.getString(RemoteConfigKeys.noticeText),
      ordersRefreshSeconds: RemoteSettings.clampRefreshSeconds(
        _values.getInt(RemoteConfigKeys.ordersRefresh),
      ),
    );
  }

  late final _Guard _guard = _Guard(timeout);
}

/// Ejecuta con tiempo límite y devuelve [fallback] ante cualquier error.
class _Guard {
  _Guard(this.timeout);

  final Duration timeout;

  Future<T> call<T>(Future<T> Function() action, T fallback) async {
    try {
      return await action().timeout(timeout);
    } on Object catch (error) {
      debugPrint('Remote Config: $error');
      return fallback;
    }
  }

  T sync<T>(T Function() action, T fallback) {
    try {
      return action();
    } on Object catch (error) {
      debugPrint('Remote Config: $error');
      return fallback;
    }
  }
}
