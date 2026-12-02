import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

enum OrdersStatus { loading, ready, failure }

class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersStatus.loading,
    this.orders = const [],
    this.error,
    this.payingOrderId,
  });

  final OrdersStatus status;
  final List<Order> orders;

  /// Error de la última carga. Con pedidos ya cargados no se muestra
  /// pantalla de error: se siguen viendo los datos anteriores.
  final Failure? error;

  /// Pedido cuyo pago con tarjeta se está iniciando.
  final int? payingOrderId;

  bool get hasActive => orders.any((o) => o.isActive);

  Order? byId(int id) => orders.where((o) => o.id == id).firstOrNull;

  @override
  List<Object?> get props => [status, orders, error, payingOrderId];
}
