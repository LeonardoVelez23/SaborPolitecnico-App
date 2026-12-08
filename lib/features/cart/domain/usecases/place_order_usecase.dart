import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';

/// Envía el carrito como pedido (RF-14). El servidor valida el stock y
/// calcula precios y total.
class PlaceOrderUseCase {
  const PlaceOrderUseCase(this._repository);

  final CartRepository _repository;

  /// [pickupAt] y [pickup] solo cuentan en pedidos en línea: se valida la
  /// hora de retiro (o que el local esté abierto si es «lo antes posible»).
  Future<Result<PlacedOrder>> call(
    Cart cart,
    OrderMode mode, {
    DateTime? pickupAt,
    PickupInfo pickup = const PickupInfo(),
    DateTime? now,
  }) async {
    if (cart.isEmpty) return Failed(ValidationFailure(MessageCode.cartEmpty));
    final online = mode == OrderMode.enLinea;
    if (online) {
      final problem = PickupRules.validate(
        pickupAt,
        now: now ?? DateTime.now(),
        info: pickup,
      );
      if (problem != null) return Failed(ValidationFailure(problem));
    }
    return _repository.placeOrder(
      cart,
      mode,
      pickupAt: online ? pickupAt : null,
    );
  }
}
