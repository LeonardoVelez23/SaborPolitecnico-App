import 'dart:async';

import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/devices_repository.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/push_preferences.dart';

/// Lo que necesita el interruptor de avisos de Perfil (cliente o personal).
abstract interface class PushSettings {
  Future<bool> isEnabled();
  Future<PushPermission> permission();

  /// Activa los avisos; si el sistema ya no muestra su diálogo, devuelve
  /// [PushPermission.denied] (hay que ir a los ajustes).
  Future<PushPermission> enable();

  /// Desactiva los avisos y borra el token del servidor.
  Future<void> disable();
}

/// Lo que necesita el diálogo que explica y pide el permiso (una sola vez).
abstract interface class PushPrompt {
  Future<bool> shouldAsk();
  Future<bool> ask();
  Future<void> declineAsk();
}

/// Registro del token FCM del dispositivo para una audiencia (clientes o
/// personal), con sus propias [PushPreferences].
///
/// - El token se registra solo mientras hay sesión ([sessionStarted]), con la
///   preferencia activada y el permiso del sistema concedido, y se renueva
///   cuando FCM lo cambia.
/// - Se borra al cerrar sesión ([signOut]), al desactivar los avisos y al
///   eliminar la cuenta. Cerrar la app o que venza la sesión **no** lo
///   borra: los avisos tienen que llegar con la app cerrada (CA-43).
class PushRegistrar implements PushSettings, PushPrompt {
  PushRegistrar(this._messaging, this._devices, this._preferences);

  final PushMessaging _messaging;
  final DevicesRepository _devices;
  final PushPreferences _preferences;

  String? _registeredToken;
  bool _sessionActive = false;
  StreamSubscription<String>? _refresh;

  /// Se abrieron las pantallas de esta audiencia (inicio de sesión).
  Future<void> sessionStarted() async {
    _sessionActive = true;
    if (!await _preferences.readEnabled()) return;
    if (await _messaging.permission() != PushPermission.granted) return;
    await _register();
  }

  /// Se cerraron esas pantallas. El token queda registrado.
  void sessionEnded() {
    _sessionActive = false;
    unawaited(_refresh?.cancel());
    _refresh = null;
  }

  /// Si conviene explicar y pedir el permiso (una sola vez, nunca se
  /// insiste): quiere avisos, no lo negó antes y aún no está concedido.
  @override
  Future<bool> shouldAsk() async =>
      await _preferences.readEnabled() &&
      !await _preferences.readPrompted() &&
      await _messaging.permission() != PushPermission.granted;

  /// Aceptó la explicación: se pide el permiso del sistema.
  @override
  Future<bool> ask() async {
    await _preferences.savePrompted();
    final granted =
        await _messaging.requestPermission() == PushPermission.granted;
    if (granted && _sessionActive) await _register();
    return granted;
  }

  /// "Ahora no": no se vuelve a preguntar (se activa desde Perfil).
  @override
  Future<void> declineAsk() => _preferences.savePrompted();

  @override
  Future<bool> isEnabled() => _preferences.readEnabled();

  @override
  Future<PushPermission> permission() => _messaging.permission();

  @override
  Future<PushPermission> enable() async {
    await _preferences.saveEnabled(enabled: true);
    var permission = await _messaging.permission();
    if (permission != PushPermission.granted) {
      await _preferences.savePrompted();
      permission = await _messaging.requestPermission();
    }
    if (permission == PushPermission.granted && _sessionActive) {
      await _register();
    }
    return permission;
  }

  @override
  Future<void> disable() async {
    await _preferences.saveEnabled(enabled: false);
    await _unregister();
  }

  /// Cierre de sesión manual: antes de terminar la sesión (hace falta el
  /// JWT para `DELETE /dispositivos`).
  Future<void> signOut() async {
    sessionEnded();
    await _unregister();
  }

  /// La cuenta se eliminó: el servidor ya borró sus dispositivos.
  Future<void> accountDeleted() async {
    sessionEnded();
    _registeredToken = null;
    await _messaging.deleteToken();
  }

  Future<void> _register() async {
    final token = await _messaging.token();
    if (token == null) return;
    if (await _send(token)) _registeredToken = token;
    _refresh ??= _messaging.onTokenRefresh.listen((token) async {
      if (_sessionActive && await _send(token)) _registeredToken = token;
    });
  }

  Future<bool> _send(String token) async {
    final result = await _devices.register(
      token: token,
      platform: _messaging.platform,
    );
    return result is Success;
  }

  Future<void> _unregister() async {
    unawaited(_refresh?.cancel());
    _refresh = null;
    final token = _registeredToken ?? await _messaging.token();
    _registeredToken = null;
    if (token != null) await _devices.unregister(token);
    await _messaging.deleteToken();
  }
}
