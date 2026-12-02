import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

/// Un pago del cliente ("Mis pagos"): pertenece a uno de sus pedidos.
class PaymentRecord extends Equatable {
  const PaymentRecord({
    required this.id,
    required this.orderId,
    required this.fecha,
    required this.valor,
    required this.metodo,
    required this.estado,
    this.referencia,
    this.place,
  });

  final int id;
  final int orderId;
  final DateTime fecha;
  final double valor;
  final PaymentMethod metodo;
  final PaymentStatus estado;

  /// Número de referencia (p. ej. `Payphone 123456` en pagos con tarjeta).
  final String? referencia;

  /// Restaurante y sucursal del pedido.
  final OrderPlace? place;

  @override
  List<Object?> get props => [
    id,
    orderId,
    fecha,
    valor,
    metodo,
    estado,
    referencia,
    place,
  ];
}

extension PaymentRecordsTotal on List<PaymentRecord> {
  /// Total de los pagos aprobados del mes de [now].
  double approvedTotalInMonth(DateTime now) => where(
    (p) =>
        p.estado == PaymentStatus.aprobado &&
        p.fecha.year == now.year &&
        p.fecha.month == now.month,
  ).fold(0, (sum, p) => sum + p.valor);
}
