import 'package:equatable/equatable.dart';

/// Estados del pedido (DERCAS 5.1). [apiValue] es el valor del backend.
enum StaffOrderStatus {
  solicitado('solicitado'),
  confirmado('confirmado'),
  enPreparacion('en preparación'),
  listo('listo'),
  entregado('entregado'),
  cancelado('cancelado');

  const StaffOrderStatus(this.apiValue);

  final String apiValue;

  bool get isFinal => this == entregado || this == cancelado;

  static StaffOrderStatus? tryParse(Object? value) =>
      values.where((s) => s.apiValue == value).firstOrNull;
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
  const StaffOrderLine({required this.nombre, required this.cantidad});

  final String nombre;
  final int cantidad;

  @override
  List<Object?> get props => [nombre, cantidad];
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
    this.mesa,
    this.clienteNombre,
    this.empleadoId,
    this.preparacionId,
    this.payment,
  });

  final int id;

  /// Fecha y hora del pedido (hora de Ecuador, la del servidor).
  final DateTime createdAt;
  final StaffOrderStatus estado;

  /// Modalidad `en línea` (lo pidió el cliente en la app).
  final bool enLinea;
  final double total;
  final List<StaffOrderLine> lines;
  final TableRef? mesa;

  /// Nombre del cliente; `null` en el consumidor final (RN-38).
  final String? clienteNombre;

  /// Responsable del pedido (RN-02).
  final int? empleadoId;
  final int? preparacionId;

  /// Solo se conoce para caja (los demás roles no leen pagos).
  final StaffPayment? payment;

  bool get isPaid => payment?.estado == StaffPaymentStatus.aprobado;

  StaffOrder withPayment(StaffPayment? payment) => StaffOrder(
    id: id,
    createdAt: createdAt,
    estado: estado,
    enLinea: enLinea,
    total: total,
    lines: lines,
    mesa: mesa,
    clienteNombre: clienteNombre,
    empleadoId: empleadoId,
    preparacionId: preparacionId,
    payment: payment,
  );

  @override
  List<Object?> get props => [
    id,
    createdAt,
    estado,
    enLinea,
    total,
    lines,
    mesa,
    clienteNombre,
    empleadoId,
    preparacionId,
    payment,
  ];
}

/// Cambios de `PUT /pedidos/:id`. Lo que es `null` no se envía.
class StaffOrderUpdate extends Equatable {
  const StaffOrderUpdate({
    required this.estado,
    this.empleadoId,
    this.preparacionId,
  });

  final StaffOrderStatus estado;
  final int? empleadoId;
  final int? preparacionId;

  @override
  List<Object?> get props => [estado, empleadoId, preparacionId];
}
