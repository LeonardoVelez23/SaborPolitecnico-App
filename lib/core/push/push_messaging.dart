import 'dart:async';

/// Permiso de notificaciones del sistema.
enum PushPermission {
  /// Concedido (o no hace falta: Android 12 o anterior).
  granted,

  /// Negado. En Android 13+ el sistema puede volver a preguntar una vez;
  /// después solo se activa desde los ajustes.
  denied,

  /// Aún no se preguntó.
  notDetermined,
}

/// Aviso recibido de FCM (RF-46). Solo trae lo necesario para abrir el
/// pedido o recargar el catálogo: nunca datos personales (RN-30).
class PushMessage {
  const PushMessage({
    this.title,
    this.body,
    this.orderId,
    this.type,
    this.branchId,
  });

  /// Lee el `data` del backend: `{tipo, pedido_id, estado, ruta}` o
  /// `{tipo: 'catalogo', sucursal_id: '<id>'}`.
  factory PushMessage.fromData(
    Map<String, dynamic> data, {
    String? title,
    String? body,
  }) => PushMessage(
    title: title,
    body: body,
    type: data['tipo'] is String ? data['tipo'] as String : null,
    orderId: int.tryParse('${data['pedido_id'] ?? ''}'),
    branchId: int.tryParse('${data['sucursal_id'] ?? ''}'),
  );

  final String? title;
  final String? body;
  final String? type;

  /// Pedido al que lleva el aviso; `null` si no trae uno válido.
  final int? orderId;

  /// Sucursal de un aviso silencioso de catálogo (`tipo == 'catalogo'`).
  final int? branchId;

  /// `true` cuando es un aviso silencioso de cambio de catálogo.
  bool get isCatalog => type == 'catalogo' && branchId != null;
}

/// Notificaciones push del dispositivo (Firebase Cloud Messaging). Los
/// widgets y los Cubits dependen de esta interfaz, nunca de Firebase.
abstract interface class PushMessaging {
  /// `android` o `ios`, como lo espera `PUT /dispositivos`.
  String get platform;

  Future<PushPermission> permission();

  /// Muestra el diálogo del sistema (si aún puede mostrarse).
  Future<PushPermission> requestPermission();

  /// Token FCM del dispositivo; `null` si no se pudo obtener.
  Future<String?> token();

  Stream<String> get onTokenRefresh;

  /// Invalida el token del dispositivo (FCM deja de entregar).
  Future<void> deleteToken();

  /// Aviso recibido con la app abierta.
  Stream<PushMessage> get onForegroundMessage;

  /// Aviso tocado con la app en segundo plano.
  Stream<PushMessage> get onMessageOpened;

  /// Aviso que abrió la app desde cerrada (una sola vez).
  Future<PushMessage?> initialMessage();

  /// Abre los ajustes de la app en el sistema.
  Future<void> openSettings();

  /// Suscribe el dispositivo a un topic de FCM (p. ej. `sucursal_<id>`).
  Future<void> subscribeToTopic(String topic);

  /// Cancela la suscripción a un topic de FCM.
  Future<void> unsubscribeFromTopic(String topic);
}

/// Sin notificaciones (tests y plataformas sin Firebase).
class NoopPushMessaging implements PushMessaging {
  const NoopPushMessaging();

  @override
  String get platform => 'android';

  @override
  Future<PushPermission> permission() async => PushPermission.denied;

  @override
  Future<PushPermission> requestPermission() async => PushPermission.denied;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Future<void> deleteToken() async {}

  @override
  Stream<PushMessage> get onForegroundMessage => const Stream.empty();

  @override
  Stream<PushMessage> get onMessageOpened => const Stream.empty();

  @override
  Future<PushMessage?> initialMessage() async => null;

  @override
  Future<void> openSettings() async {}

  @override
  Future<void> subscribeToTopic(String topic) async {}

  @override
  Future<void> unsubscribeFromTopic(String topic) async {}
}
