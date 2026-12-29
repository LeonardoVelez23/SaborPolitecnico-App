import 'package:equatable/equatable.dart';

/// Estados del pedido (DERCAS 5.1, M14). [apiValue] es el valor del backend.
enum StaffOrderStatus {
  solicitado('solicitado'),
  confirmado('confirmado'),
  enPreparacion('en preparación'),
  listo('listo'),
  enCamino('en camino'),
  entregado('entregado'),
  cancelado('cancelado'),

  /// Estado futuro o no reconocido: nunca debe romper la lista del personal.
  desconocido('');

  const StaffOrderStatus(this.apiValue);

  final String apiValue;

  bool get isFinal => this == entregado || this == cancelado;

  static StaffOrderStatus? tryParse(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return values
        .where((s) => s != desconocido && s.apiValue == value)
        .firstOrNull;
  }

  /// Nunca falla: un valor desconocido se representa con [desconocido].
  static StaffOrderStatus fromApi(Object? value) =>
      tryParse(value) ?? desconocido;
}

/// Modalidad del pedido (DERCAS 5.1, M14).
enum StaffOrderModality {
  enLinea('en línea'),
  presencial('presencial'),
  domicilio('domicilio'),

  /// Modalidad futura o no reconocida: nunca debe romper la lista.
  desconocida('');

  const StaffOrderModality(this.apiValue);

  final String apiValue;

  static StaffOrderModality? tryParse(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return values
        .where((m) => m != desconocida && m.apiValue == value)
        .firstOrNull;
  }

  /// Nunca falla: un valor desconocido se representa con [desconocida].
  static StaffOrderModality fromApi(Object? value) =>
      tryParse(value) ?? desconocida;
}

enum StaffPaymentMethod {
  efectivo,
  tarjeta,
  transferencia;

  static StaffPaymentMethod? tryParse(Object? value) =>
      values.where((m) => m.name == value).firstOrNull;
}

enum StaffPaymentStatus {
  pendiente,
  aprobado,
  rechazado,
  reembolsado;

  static StaffPaymentStatus? tryParse(Object? value) =>
      values.where((s) => s.name == value).firstOrNull;
}

/// Pago registrado de un pedido (`GET /pagos`).
class StaffPayment extends Equatable {
  const StaffPayment({
    required this.id,
    required this.orderId,
    required this.estado,
    required this.metodo,
  });

  final int id;
  final int orderId;
  final StaffPaymentStatus estado;
  final StaffPaymentMethod metodo;

  @override
  List<Object?> get props => [id, orderId, estado, metodo];
}

class StaffOrderLine extends Equatable {
  const StaffOrderLine({
    required this.nombre,
    required this.cantidad,
    this.nota,
  });

  final String nombre;
  final int cantidad;

  /// Indicación del cliente para la cocina («sin cebolla»); `null` si no hay.
  final String? nota;

  @override
  List<Object?> get props => [nombre, cantidad, nota];
}

/// Mesa de un pedido: solo id y nombre.
class TableRef extends Equatable {
  const TableRef({required this.id, required this.nombre});

  final int id;
  final String nombre;

  @override
  List<Object?> get props => [id, nombre];
}

/// Pedido tal como lo ve el personal (`GET /pedidos`).
class StaffOrder extends Equatable {
  const StaffOrder({
    required this.id,
    required this.createdAt,
    required this.estado,
    required this.enLinea,
    required this.total,
    required this.lines,
    StaffOrderModality? modalidad,
    this.mesa,
    this.clienteNombre,
    this.empleadoId,
    this.preparacionId,
    this.repartidorId,
    this.repartidorNombre,
    this.costoEnvio = 0,
    this.distanciaKm,
    this.enCaminoEn,
    this.estadoRaw,
    this.modalidadRaw,
    this.payment,
    this.horaRetiro,
    this.requiereCodigo,
    this.codigoBloqueado = false,
    this.avisoDemoraEn,
  }) : modalidad =
           modalidad ??
           (enLinea
               ? StaffOrderModality.enLinea
               : StaffOrderModality.presencial);

  final int id;

  /// Fecha y hora del pedido (hora de Ecuador, la del servidor).
  final DateTime createdAt;
  final StaffOrderStatus estado;

  /// Modalidad `en línea` (lo pidió el cliente para retirar en el local).
  final bool enLinea;

  /// Modalidad completa (`en línea`, `presencial`, `domicilio`, `desconocida`).
  final StaffOrderModality modalidad;
  final double total;
  final List<StaffOrderLine> lines;
  final TableRef? mesa;

  /// Nombre del cliente; `null` en el consumidor final (RN-38).
  final String? clienteNombre;

  /// Responsable del pedido (RN-02).
  final int? empleadoId;
  final int? preparacionId;

  /// Repartidor asignado a un pedido a domicilio (`repartidor_id`), si ya lo
  /// tomó alguien.
  final int? repartidorId;

  /// Nombre del repartidor asignado; `null` si aún espera repartidor o el
  /// servidor no lo incluyó.
  final String? repartidorNombre;

  /// Costo de envío congelado en el pedido (`costo_envio`, RN-90).
  final double costoEnvio;

  /// Distancia en km de la sucursal a la dirección (`distancia_km`).
  final double? distanciaKm;

  /// Instante en que el repartidor salió con el pedido (`en_camino_en`).
  final DateTime? enCaminoEn;

  /// Texto crudo recibido del servidor cuando [estado] es [StaffOrderStatus.desconocido].
  final String? estadoRaw;

  /// Texto crudo recibido del servidor cuando [modalidad] es [StaffOrderModality.desconocida].
  final String? modalidadRaw;

  /// Solo se conoce para caja (los demás roles no leen pagos).
  final StaffPayment? payment;

  /// Hora de retiro programada por el cliente; `null` = lo antes posible.
  final DateTime? horaRetiro;

  /// El servidor pide el código de retiro al entregarlo (`requiere_codigo`);
  /// `null` si no lo informó (entonces vale ser en línea o domicilio).
  final bool? requiereCodigo;

  /// Ya se agotaron los intentos del código (`codigo_bloqueado`).
  final bool codigoBloqueado;

  /// Cuándo se avisó al local que seguía sin confirmar (`aviso_demora_en`);
  /// `null` si no hubo aviso.
  final DateTime? avisoDemoraEn;

  bool get isDelivery => modalidad == StaffOrderModality.domicilio;

  /// Se avisó la demora y aún no se confirma (RF-102).
  bool get hasDelayNotice =>
      avisoDemoraEn != null && estado == StaffOrderStatus.solicitado;

  /// Entregarlo exige el código de retiro del cliente.
  bool get needsPickupCode => requiereCodigo ?? (enLinea || isDelivery);

  /// Cuándo debe estar listo: la hora de retiro o, si no hay, la de creación.
  /// Ordena la cola de cocina.
  DateTime get dueAt => horaRetiro ?? createdAt;

  bool get hasNotes => lines.any((l) => l.nota != null);

  bool get isPaid => payment?.estado == StaffPaymentStatus.aprobado;

  StaffOrder withPayment(StaffPayment? payment) => StaffOrder(
    id: id,
    createdAt: createdAt,
    estado: estado,
    enLinea: enLinea,
    modalidad: modalidad,
    total: total,
    lines: lines,
    mesa: mesa,
    clienteNombre: clienteNombre,
    empleadoId: empleadoId,
    preparacionId: preparacionId,
    repartidorId: repartidorId,
    repartidorNombre: repartidorNombre,
    costoEnvio: costoEnvio,
    distanciaKm: distanciaKm,
    enCaminoEn: enCaminoEn,
    estadoRaw: estadoRaw,
    modalidadRaw: modalidadRaw,
    payment: payment,
    horaRetiro: horaRetiro,
    requiereCodigo: requiereCodigo,
    codigoBloqueado: codigoBloqueado,
    avisoDemoraEn: avisoDemoraEn,
  );

  @override
  List<Object?> get props => [
    id,
    createdAt,
    estado,
    enLinea,
    modalidad,
    total,
    lines,
    mesa,
    clienteNombre,
    empleadoId,
    preparacionId,
    repartidorId,
    repartidorNombre,
    costoEnvio,
    distanciaKm,
    enCaminoEn,
    estadoRaw,
    modalidadRaw,
    payment,
    horaRetiro,
    requiereCodigo,
    codigoBloqueado,
    avisoDemoraEn,
  ];
}

/// Cambios de `PUT /pedidos/:id`. Lo que es `null` no se envía.
class StaffOrderUpdate extends Equatable {
  const StaffOrderUpdate({
    required this.estado,
    this.empleadoId,
    this.preparacionId,
    this.codigoRetiro,
    this.entregaSinCodigo = false,
  });

  final StaffOrderStatus estado;
  final int? empleadoId;
  final int? preparacionId;

  /// Código de retiro que dicta el cliente; solo al entregar un pedido en
  /// línea (RF-98).
  final String? codigoRetiro;

  /// Entrega sin código tras agotar los intentos (`entrega_sin_codigo`); solo
  /// el admin de sucursal.
  final bool entregaSinCodigo;

  @override
  List<Object?> get props => [
    estado,
    empleadoId,
    preparacionId,
    codigoRetiro,
    entregaSinCodigo,
  ];
}
