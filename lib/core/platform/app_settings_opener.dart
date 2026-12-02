import 'package:geolocator/geolocator.dart';

/// Abre los ajustes de la app en el sistema operativo.
abstract interface class AppSettingsOpener {
  Future<void> openAppSettings();
}

/// Implementación que delega en `Geolocator.openAppSettings`.
class GeolocatorAppSettingsOpener implements AppSettingsOpener {
  const GeolocatorAppSettingsOpener();

  @override
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }
}

/// No abre ajustes (tests).
class NoopAppSettingsOpener implements AppSettingsOpener {
  const NoopAppSettingsOpener();

  @override
  Future<void> openAppSettings() async {}
}
