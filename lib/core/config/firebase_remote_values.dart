import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sabor_politecnico/core/config/remote_app_config.dart';
import 'package:sabor_politecnico/core/config/remote_config_keys.dart';

/// [RemoteValues] con Firebase Remote Config.
class FirebaseRemoteValues implements RemoteValues {
  FirebaseRemoteValues([FirebaseRemoteConfig? remoteConfig])
    : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  final FirebaseRemoteConfig _remoteConfig;

  @override
  Future<void> initialize() async {
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 3),
        // En depuración se lee siempre; publicada, como mucho cada hora.
        minimumFetchInterval: kDebugMode
            ? Duration.zero
            : const Duration(hours: 1),
      ),
    );
    await _remoteConfig.setDefaults(RemoteConfigKeys.defaults);
  }

  @override
  Future<void> fetchAndActivate() => _remoteConfig.fetchAndActivate();

  @override
  int getInt(String key) => _remoteConfig.getInt(key);

  @override
  bool getBool(String key) => _remoteConfig.getBool(key);

  @override
  String getString(String key) => _remoteConfig.getString(key);
}

/// Número de compilación instalado (`versionCode` en Android).
Future<int> installedBuildNumber() async {
  final info = await PackageInfo.fromPlatform();
  return int.tryParse(info.buildNumber) ?? 0;
}
