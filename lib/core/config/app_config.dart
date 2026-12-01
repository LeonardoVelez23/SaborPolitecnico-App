import 'package:sabor_politecnico/core/config/remote_settings.dart';

/// Configuración remota y versión instalada. La implementación con Firebase
/// está en `firebase_app_config.dart`; las vistas y los Cubits solo ven
/// esta interfaz.
abstract interface class AppConfig {
  /// Configuración activa (los valores por defecto hasta que [load] termine).
  RemoteSettings get settings;

  /// Número de compilación instalado (`buildNumber`).
  int get installedBuild;

  /// Lee la configuración. Nunca lanza ni tarda más de su tiempo límite: si
  /// falla, queda la última activada o los valores por defecto (RN-35).
  Future<void> load();
}

extension AppConfigUpdate on AppConfig {
  UpdateRequirement get update => settings.updateFor(installedBuild);
}

/// Configuración fija: la de los tests y la que se usa sin Firebase.
class StaticAppConfig implements AppConfig {
  StaticAppConfig({
    this.settings = RemoteSettings.defaults,
    this.installedBuild = 1,
  });

  @override
  RemoteSettings settings;

  @override
  int installedBuild;

  @override
  Future<void> load() async {}
}
