import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:sabor_politecnico/core/app_check/app_check_token_source.dart';

/// App Check con Play Integrity (Android) y App Attest con DeviceCheck de
/// respaldo (iOS). En depuración usa el proveedor de depuración: su token
/// sale en el log y se registra en la consola de Firebase.
class FirebaseAppCheckTokenSource implements AppCheckTokenSource {
  FirebaseAppCheckTokenSource({FirebaseAppCheck? appCheck})
    : _appCheck = appCheck ?? FirebaseAppCheck.instance;

  final FirebaseAppCheck _appCheck;
  Future<void>? _activation;
  bool _activated = false;

  Future<void> _activate() => _activation ??= _appCheck.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleAppAttestWithDeviceCheckFallbackProvider(),
  );

  @override
  Future<String?> token() async {
    try {
      await _activate();
      _activated = true;
      return await _appCheck.getToken();
    } on Object catch (error) {
      // Sin Google Play, sin red o sin cuota: decide el servidor (RN-36).
      // Si falló la activación, la próxima petición lo vuelve a intentar.
      if (!_activated) _activation = null;
      debugPrint('App Check sin token: ${error.runtimeType}');
      return null;
    }
  }
}
