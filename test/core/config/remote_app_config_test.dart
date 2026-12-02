import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/config/app_config.dart';
import 'package:sabor_politecnico/core/config/remote_app_config.dart';
import 'package:sabor_politecnico/core/config/remote_config_keys.dart';
import 'package:sabor_politecnico/core/config/remote_settings.dart';

/// Remote Config falso: [values] son los activados; [fetch] decide qué pasa
/// al descargar.
class _FakeRemoteValues implements RemoteValues {
  _FakeRemoteValues({Map<String, Object>? values, this.fetch})
    : values = {...RemoteConfigKeys.defaults, ...?values};

  final Map<String, Object> values;
  final Future<void> Function()? fetch;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> fetchAndActivate() => fetch?.call() ?? Future.value();

  @override
  int getInt(String key) => values[key]! as int;

  @override
  bool getBool(String key) => values[key]! as bool;

  @override
  String getString(String key) => values[key]! as String;
}

RemoteAppConfig _config(
  _FakeRemoteValues values, {
  int build = 10,
  TargetPlatform platform = TargetPlatform.android,
}) => RemoteAppConfig(
  values,
  installedBuild: () async => build,
  platform: platform,
  timeout: const Duration(milliseconds: 50),
);

void main() {
  test('lee los parámetros de Android y acota el intervalo', () async {
    final config = _config(
      _FakeRemoteValues(
        values: {
          RemoteConfigKeys.minimumAndroid: 12,
          RemoteConfigKeys.minimumIos: 99,
          RemoteConfigKeys.cardPayment: false,
          RemoteConfigKeys.noticeActive: true,
          RemoteConfigKeys.noticeText: ' Hoy cerramos a las 15:00 ',
          RemoteConfigKeys.ordersRefresh: 120,
        },
      ),
    );

    await config.load();

    expect(config.installedBuild, 10);
    expect(config.settings.minimumBuild, 12);
    expect(config.settings.cardPaymentEnabled, isFalse);
    expect(config.settings.notice, 'Hoy cerramos a las 15:00');
    expect(config.settings.ordersRefreshSeconds, 30);
    expect(config.update, UpdateRequirement.required);
  });

  test('en iOS usa los parámetros de iOS', () async {
    final config = _config(
      _FakeRemoteValues(values: {RemoteConfigKeys.minimumIos: 7}),
      platform: TargetPlatform.iOS,
    );

    await config.load();

    expect(config.settings.minimumBuild, 7);
  });

  test('si la descarga falla, arranca con lo activado (CA-51)', () async {
    final config = _config(
      _FakeRemoteValues(fetch: () async => throw Exception('sin conexión')),
    );

    await config.load();

    expect(config.settings, RemoteSettings.defaults);
    expect(config.update, UpdateRequirement.none);
  });

  test('si la descarga tarda, no espera más del límite (CA-51)', () async {
    final never = Completer<void>();
    final config = _config(
      _FakeRemoteValues(
        values: {RemoteConfigKeys.ordersRefresh: 10},
        fetch: () => never.future,
      ),
    );

    final watch = Stopwatch()..start();
    await config.load();

    expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
    // Sigue con la última configuración activada.
    expect(config.settings.ordersRefreshSeconds, 10);
  });

  test('la versión recomendada solo avisa', () {
    const settings = RemoteSettings(minimumBuild: 5, recommendedBuild: 8);

    expect(settings.updateFor(4), UpdateRequirement.required);
    expect(settings.updateFor(5), UpdateRequirement.recommended);
    expect(settings.updateFor(8), UpdateRequirement.none);
  });

  test('el aviso inactivo o vacío no se muestra', () {
    expect(const RemoteSettings(noticeText: 'Hola').notice, isNull);
    expect(const RemoteSettings(noticeActive: true).notice, isNull);
  });
}
