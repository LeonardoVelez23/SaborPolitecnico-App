import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/reorder.dart';

enum CartStatus { editing, submitting, failure, placed }

class CartState extends Equatable {
  const CartState({
    this.cart = const Cart(),
    this.mode = OrderMode.enLinea,
    this.status = CartStatus.editing,
    this.error,
    this.placedOrder,
    this.loading = false,
    this.pickupAt,
    this.reorderNotice,
  });

  final Cart cart;
  final OrderMode mode;
  final CartStatus status;
  final Failure? error;

  /// Último pedido enviado (para el aviso y llevar a Mis pedidos).
  final PlacedOrder? placedOrder;

  /// Leyendo el carrito guardado en el servidor.
  final bool loading;

  /// Hora de retiro programada (solo pedidos en línea); `null` = lo antes
  /// posible.
  final DateTime? pickupAt;

  /// Resumen de «Pedir de nuevo» mientras el cliente no lo cierre.
  final ReorderNotice? reorderNotice;

  bool get isSubmitting => status == CartStatus.submitting;

  CartState copyWith({
    Cart? cart,
    OrderMode? mode,
    CartStatus? status,
    Failure? Function()? error,
    PlacedOrder? Function()? placedOrder,
    bool? loading,
    DateTime? Function()? pickupAt,
    ReorderNotice? Function()? reorderNotice,
  }) => CartState(
    cart: cart ?? this.cart,
    mode: mode ?? this.mode,
    status: status ?? this.status,
    error: error != null ? error() : this.error,
    placedOrder: placedOrder != null ? placedOrder() : this.placedOrder,
    loading: loading ?? this.loading,
    pickupAt: pickupAt != null ? pickupAt() : this.pickupAt,
    reorderNotice: reorderNotice != null ? reorderNotice() : this.reorderNotice,
  );

  @override
  List<Object?> get props => [
    cart,
    mode,
    status,
    error,
    placedOrder,
    loading,
    pickupAt,
    reorderNotice,
  ];
}
