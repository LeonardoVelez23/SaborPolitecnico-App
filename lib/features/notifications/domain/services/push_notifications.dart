import 'dart:async';

import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/devices_repository.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/push_preferences.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_registrar.dart';

/// Avisos del pedido en este dispositivo (RF-46, RF-47, RN-31).
///
/// - El token se registra solo con sesión de **cliente**, con la preferencia
///   activada y con el permiso del sistema concedido, y se renueva cuando
///   FCM lo cambia.
/// - Se borra al cerrar sesión, al desactivar los avisos y al eliminar la
///   cuenta. Cerrar la app o que venza la sesión **no** lo borra: los avisos
///   tienen que llegar con la app cerrada (CA-43).
/// - El registro del token es de [PushRegistrar]; esta clase recibe los
///   avisos tocados y los reparte: del cliente ([pendingOrder]) y del personal
///   ([hasPendingStaffAlert]), sin mezclarlos.
/// - El aviso tocado deja el pedido en [pendingOrder] (y lo emite en
///   [pendingOrders]); las pantallas del cliente lo abren cuando hay sesión
///   (con la app cerrada, primero hay que iniciar sesión).
class PushNotifications implements PushSettings, PushPrompt {
  PushNotifications(
    this._messaging,
    DevicesRepository devices,
    PushPreferences preferences,
  ) : _registrar = PushRegistrar(_messaging, devices, preferences);

  final PushMessaging _messaging;
  final PushRegistrar _registrar;
  final StreamController<int> _pending = StreamController.broadcast();

  /// Pedido del último aviso tocado, hasta que se abre ([orderOpened]).
  int? get pendingOrder => _pendingOrder;
  int? _pendingOrder;

  /// Emite cada pedido de un aviso tocado.
  Stream<int> get pendingOrders => _pending.stream;

  /// Último aviso de pedido demorado tocado (para el personal), hasta que
  /// se abre ([staffAlertOpened]).
  bool get hasPendingStaffAlert => _pendingStaffAlert;
  bool _pendingStaffAlert = false;

  /// Emite cada aviso de pedido demorado tocado.
  Stream<void> get staffAlertsOpened => _staffPending.stream;
  final StreamController<void> _staffPending = StreamController.broadcast();

  StreamSubscription<PushMessage>? _opened;

  /// Avisos del cliente recibidos con la app abierta (excluye los silenciosos
  /// de catálogo y los del personal).
  Stream<PushMessage> get foregroundMessages => _messaging.onForegroundMessage
      .where((m) => !m.isCatalog && !m.isDelayedOrder);

  /// Avisos de pedidos demorados recibidos con la app abierta (personal).
  Stream<PushMessage> get staffForegroundMessages =>
      _messaging.onForegroundMessage.where((m) => m.isDelayedOrder);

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
    // El aviso del personal nunca abre un pedido del cliente.
    if (message.isDelayedOrder) {
      _pendingStaffAlert = true;
      _staffPending.add(null);
      return;
    }
    if (message.orderId case final id?) {
      _pendingOrder = id;
      _pending.add(id);
    }
  }

  /// El pedido pendiente ya se abrió.
  void orderOpened() => _pendingOrder = null;

  /// El aviso del personal ya se abrió.
  void staffAlertOpened() => _pendingStaffAlert = false;

  /// Se abrieron las pantallas del cliente (inicio de sesión).
  Future<void> clientSessionStarted() async {
    // Un aviso del personal que quedó sin abrir no es de esta sesión.
    _pendingStaffAlert = false;
    await _registrar.sessionStarted();
  }

  /// Se cerraron las pantallas del cliente. El token queda registrado.
  void clientSessionEnded() => _registrar.sessionEnded();

  @override
  Future<bool> shouldAsk() => _registrar.shouldAsk();

  @override
  Future<bool> ask() => _registrar.ask();

  @override
  Future<void> declineAsk() => _registrar.declineAsk();

  @override
  Future<bool> isEnabled() => _registrar.isEnabled();

  @override
  Future<PushPermission> permission() => _registrar.permission();

  @override
  Future<PushPermission> enable() => _registrar.enable();

  @override
  Future<void> disable() => _registrar.disable();

  /// Cierre de sesión manual: antes de terminar la sesión (hace falta el
  /// JWT para `DELETE /dispositivos`).
  Future<void> signOut() => _registrar.signOut();

  /// La cuenta se eliminó: el servidor ya borró sus dispositivos.
  Future<void> accountDeleted() => _registrar.accountDeleted();
}
