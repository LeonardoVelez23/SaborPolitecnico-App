import 'package:equatable/equatable.dart';

/// Estados del pedido (DERCAS 5.1, M14). [apiValue] es el valor del backend.
enum OrderStatus {
  solicitado('solicitado'),
  confirmado('confirmado'),
  enPreparacion('en preparación'),
  listo('listo'),
  enCamino('en camino'),
  entregado('entregado'),
  cancelado('cancelado'),

  /// Estado futuro o no reconocido: nunca debe romper la app.
  desconocido('');

  const OrderStatus(this.apiValue);

  final String apiValue;

  /// Entregado o cancelado: ya no cambia.
  bool get isFinal => this == entregado || this == cancelado;

  /// Pasos del avance según la modalidad (sin cancelado ni desconocido).
  /// Solo `domicilio` pasa por `en camino`.
  static List<OrderStatus> flowFor(OrderModality modalidad) =>
      switch (modalidad) {
        OrderModality.domicilio => const [
          solicitado,
          confirmado,
          enPreparacion,
          listo,
          enCamino,
          entregado,
        ],
        OrderModality.enLinea ||
        OrderModality.presencial ||
        OrderModality.desconocida => const [
          solicitado,
          confirmado,
          enPreparacion,
          listo,
          entregado,
        ],
      };

  static OrderStatus? tryParse(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return values
        .where((s) => s != desconocido && s.apiValue == value)
        .firstOrNull;
  }

  /// Nunca falla: un valor desconocido se representa con [desconocido].
  static OrderStatus fromApi(Object? value) => tryParse(value) ?? desconocido;
}

enum OrderModality {
  enLinea('en línea'),
  presencial('presencial'),
  domicilio('domicilio'),

  /// Modalidad futura o no reconocida: nunca debe romper la app.
  desconocida('');

  const OrderModality(this.apiValue);

  final String apiValue;

  static OrderModality? tryParse(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return values
        .where((m) => m != desconocida && m.apiValue == value)
        .firstOrNull;
  }

  /// Nunca falla: un valor desconocido se representa con [desconocida].
  static OrderModality fromApi(Object? value) => tryParse(value) ?? desconocida;
}

enum PaymentStatus {
  pendiente,
  aprobado,
  rechazado,
  reembolsado;

  static PaymentStatus? tryParse(Object? value) =>
      values.where((s) => s.name == value).firstOrNull;
}

enum PaymentMethod {
  efectivo,
  tarjeta,
  transferencia;

  static PaymentMethod? tryParse(Object? value) =>
      values.where((m) => m.name == value).firstOrNull;
}

/// Copia congelada de la dirección de entrega de un pedido (`direccion_entrega`).
class OrderDeliveryAddress extends Equatable {
  const OrderDeliveryAddress({
    required this.alias,
    required this.calle,
    this.referencia,
    this.latitud,
    this.longitud,
  });

  final String alias;
  final String calle;
  final String? referencia;
  final double? latitud;
  final double? longitud;

  @override
  List<Object?> get props => [alias, calle, referencia, latitud, longitud];
}

/// Línea del pedido con el precio que se cobró (RN-07).
class OrderLine extends Equatable {
  const OrderLine({
    required this.nombre,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
    this.imagenCodigo,
    this.imageUrl,
    this.productoId,
    this.nota,
  });

  /// Id del producto (para «Pedir de nuevo»); `null` si el servidor no lo
  /// envió.
  final int? productoId;

  /// Indicación para la cocina que pidió el cliente; `null` si no hay.
  final String? nota;

  final String nombre;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;
  final String? imagenCodigo;

  /// URL pública de la foto del producto en el servidor (`imagen_url`).
  final String? imageUrl;

  @override
  List<Object?> get props => [
    nombre,
    cantidad,
    precioUnitario,
    subtotal,
    imagenCodigo,
    imageUrl,
    productoId,
    nota,
  ];
}

class Payment extends Equatable {
  const Payment({
    required this.valor,
    required this.metodo,
    required this.estado,
    this.referencia,
    this.fecha,
  });

  final double valor;
  final PaymentMethod metodo;
  final PaymentStatus estado;

  /// Número de referencia (en tarjeta, `Payphone <transacción>`).
  final String? referencia;

  /// Fecha y hora del registro del pago.
  final DateTime? fecha;

  @override
  List<Object?> get props => [valor, metodo, estado, referencia, fecha];
}

/// Restaurante y sucursal donde se hizo un pedido (DERCAS 12).
class OrderPlace extends Equatable {
  const OrderPlace({
    required this.restaurante,
    required this.sucursal,
    this.sucursalId,
  });

  final String restaurante;
  final String sucursal;

  /// Id de la sucursal; `null` si el servidor no lo envió.
  final int? sucursalId;

  /// "Restaurante · Sucursal".
  String get label => '$restaurante · $sucursal';

  @override
  List<Object?> get props => [restaurante, sucursal, sucursalId];
}

/// Pedido del cliente (RF-26, RF-28, M14).
class Order extends Equatable {
  const Order({
    required this.id,
    required this.createdAt,
    required this.modalidad,
    required this.estado,
    required this.total,
    required this.lines,
    this.payment,
    this.place,
    this.calificacion,
    this.horaRetiro,
    this.listoEstimadoEn,
    this.codigoRetiro,
    this.costoEnvio = 0,
    this.direccionEntrega,
    this.enCaminoEn,
    this.llegadaEstimadaEn,
    this.estadoRaw,
    this.modalidadRaw,
  });

  final int id;

  /// Fecha y hora del pedido (hora de Ecuador, la del servidor).
  final DateTime createdAt;
  final OrderModality modalidad;
  final OrderStatus estado;
  final double total;
  final List<OrderLine> lines;
  final Payment? payment;

  /// Dónde se hizo; `null` si el servidor no lo envió.
  final OrderPlace? place;

  /// Estrellas (1 a 5) con que el cliente calificó el pedido; `null` si no.
  final int? calificacion;

  /// Hora de retiro programada (`hora_retiro`); `null` = lo antes posible.
  final DateTime? horaRetiro;

  /// Cuándo se estima que estará listo (`listo_estimado_en`); `null` si ya
  /// está listo, terminó o el servidor no lo calcula.
  final DateTime? listoEstimadoEn;

  /// Código de 4 dígitos que el cliente dice en caja o al repartidor
  /// (`codigo_retiro`, RF-98, M14); `null` en pedidos presenciales.
  final String? codigoRetiro;

  /// Costo de envío congelado en el pedido (`costo_envio`, RN-90).
  final double costoEnvio;

  /// Copia de la dirección de entrega (`direccion_entrega`); `null` si no es
  /// a domicilio o el cliente borró su cuenta.
  final OrderDeliveryAddress? direccionEntrega;

  /// Instante en que el repartidor marcó el pedido `en camino` (`en_camino_en`).
  final DateTime? enCaminoEn;

  /// Hora estimada de llegada para domicilio (`llegada_estimada_en`).
  final DateTime? llegadaEstimadaEn;

  /// Texto crudo recibido del servidor cuando [estado] es [OrderStatus.desconocido].
  final String? estadoRaw;

  /// Texto crudo recibido del servidor cuando [modalidad] es [OrderModality.desconocida].
  final String? modalidadRaw;

  bool get isDelivery => modalidad == OrderModality.domicilio;

  /// Suma de los productos sin el costo de envío.
  double get subtotalProductos => lines.fold(0, (sum, l) => sum + l.subtotal);

  /// Se muestra el código: pedido en línea o a domicilio que aún no terminó.
  bool get showsPickupCode =>
      codigoRetiro != null &&
      (modalidad == OrderModality.enLinea || isDelivery) &&
      isActive;

  /// Se muestra la llegada estimada: domicilio activo con hora informada.
  bool get showsArrivalEstimate =>
      isDelivery && llegadaEstimadaEn != null && isActive;

  /// Se muestra la hora estimada de preparación: pedidos no listos que no
  /// muestran llegada estimada de domicilio.
  bool get showsReadyEstimate =>
      !showsArrivalEstimate &&
      listoEstimadoEn != null &&
      (estado == OrderStatus.solicitado ||
          estado == OrderStatus.confirmado ||
          estado == OrderStatus.enPreparacion);

  /// Se puede pedir de nuevo: ya terminó (entregado o cancelado).
  bool get canReorder => estado.isFinal;

  /// Se puede calificar: entregado y todavía sin calificación.
  bool get canRate => estado == OrderStatus.entregado && calificacion == null;

  bool get isActive => !estado.isFinal;

  /// Se puede pagar con tarjeta (RF-22, M14): desde que se hace el pedido, si
  /// no está cancelado, no tiene un pago cerrado, y en domicilio solo antes de
  /// `en camino`.
  bool get canPayByCard =>
      estado != OrderStatus.cancelado &&
      !(isDelivery &&
          (estado == OrderStatus.enCamino ||
              estado == OrderStatus.entregado)) &&
      (payment == null || payment!.estado == PaymentStatus.pendiente);

  int get unidades => lines.fold(0, (sum, l) => sum + l.cantidad);

  @override
  List<Object?> get props => [
    id,
    createdAt,
    modalidad,
    estado,
    total,
    lines,
    payment,
    place,
    calificacion,
    horaRetiro,
    listoEstimadoEn,
    codigoRetiro,
    costoEnvio,
    direccionEntrega,
    enCaminoEn,
    llegadaEstimadaEn,
    estadoRaw,
    modalidadRaw,
  ];
}
