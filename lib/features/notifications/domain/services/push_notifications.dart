import 'dart:async';

import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/devices_repository.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/push_preferences.dart';

/// Avisos del pedido en este dispositivo (RF-46, RF-47, RN-31).
///
/// - El token se registra solo con sesión de **cliente**, con la preferencia
///   activada y con el permiso del sistema concedido, y se renueva cuando
///   FCM lo cambia.
/// - Se borra al cerrar sesión, al desactivar los avisos y al eliminar la
///   cuenta. Cerrar la app o que venza la sesión **no** lo borra: los avisos
///   tienen que llegar con la app cerrada (CA-43).
/// - El aviso tocado deja el pedido en [pendingOrder] (y lo emite en
///   [pendingOrders]); las pantallas del cliente lo abren cuando hay sesión
///   (con la app cerrada, primero hay que iniciar sesión).
class PushNotifications {
  PushNotifications(this._messaging, this._devices, this._preferences);

  final PushMessaging _messaging;
  final DevicesRepository _devices;
  final PushPreferences _preferences;
  final StreamController<int> _pending = StreamController.broadcast();

  /// Pedido del último aviso tocado, hasta que se abre ([orderOpened]).
  int? get pendingOrder => _pendingOrder;
  int? _pendingOrder;

  /// Emite cada pedido de un aviso tocado.
  Stream<int> get pendingOrders => _pending.stream;

  String? _registeredToken;
  bool _clientSession = false;
  StreamSubscription<String>? _refresh;
  StreamSubscription<PushMessage>? _opened;

  /// Avisos recibidos con la app abierta (excluye los silenciosos de catálogo).
  Stream<PushMessage> get foregroundMessages =>
      _messaging.onForegroundMessage.where((m) => !m.isCatalog);

  /// Al arrancar la app: escucha los avisos tocados (también el que la abrió).
  Future<void> start() async {
    _opened ??= _messaging.onMessageOpened.listen(_openOrder);
    try {
      if (await _messaging.initialMessage() case final message?) {
        _openOrder(message);
      }
    } on Object {
      // Sin el aviso inicial, la app abre como siempre.
    }
  }

  void _openOrder(PushMessage message) {
    if (message.isCatalog) return;
    if (message.orderId case final id?) {
      _pendingOrder = id;
      _pending.add(id);
    }
  }

  /// El pedido pendiente ya se abrió.
  void orderOpened() => _pendingOrder = null;

  /// Se abrieron las pantallas del cliente (inicio de sesión).
  Future<void> clientSessionStarted() async {
    _clientSession = true;
    if (!await _preferences.readEnabled()) return;
    if (await _messaging.permission() != PushPermission.granted) return;
    await _register();
  }

  /// Se cerraron las pantallas del cliente. El token queda registrado.
  void clientSessionEnded() {
    _clientSession = false;
    unawaited(_refresh?.cancel());
    _refresh = null;
  }

  /// Si conviene explicar y pedir el permiso (una sola vez, nunca se
  /// insiste): el cliente quiere avisos, no lo negó antes y aún no está.
  Future<bool> shouldAsk() async =>
      await _preferences.readEnabled() &&
      !await _preferences.readPrompted() &&
      await _messaging.permission() != PushPermission.granted;

  /// El cliente aceptó la explicación: se pide el permiso del sistema.
  Future<bool> ask() async {
    await _preferences.savePrompted();
    final granted =
        await _messaging.requestPermission() == PushPermission.granted;
    if (granted && _clientSession) await _register();
    return granted;
  }

  /// "Ahora no": no se vuelve a preguntar (se activa desde Perfil).
  Future<void> declineAsk() => _preferences.savePrompted();

  Future<bool> isEnabled() => _preferences.readEnabled();

  Future<PushPermission> permission() => _messaging.permission();

  /// Activa los avisos desde Perfil. Si el sistema ya no muestra su
  /// diálogo, devuelve [PushPermission.denied] (hay que ir a los ajustes).
  Future<PushPermission> enable() async {
    await _preferences.saveEnabled(enabled: true);
    var permission = await _messaging.permission();
    if (permission != PushPermission.granted) {
      await _preferences.savePrompted();
      permission = await _messaging.requestPermission();
    }
    if (permission == PushPermission.granted && _clientSession) {
      await _register();
    }
    return permission;
  }

  /// Desactiva los avisos desde Perfil: borra el token del servidor.
  Future<void> disable() async {
    await _preferences.saveEnabled(enabled: false);
    await _unregister();
  }

  /// Cierre de sesión manual: antes de terminar la sesión (hace falta el
  /// JWT para `DELETE /dispositivos`).
  Future<void> signOut() async {
    clientSessionEnded();
    await _unregister();
  }

  /// La cuenta se eliminó: el servidor ya borró sus dispositivos.
  Future<void> accountDeleted() async {
    clientSessionEnded();
    _registeredToken = null;
    await _messaging.deleteToken();
  }

  Future<void> openSettings() => _messaging.openSettings();

  Future<void> _register() async {
    final token = await _messaging.token();
    if (token == null) return;
    if (await _send(token)) _registeredToken = token;
    _refresh ??= _messaging.onTokenRefresh.listen((token) async {
      if (_clientSession && await _send(token)) _registeredToken = token;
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
