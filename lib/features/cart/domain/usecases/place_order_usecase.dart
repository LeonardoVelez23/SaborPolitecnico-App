import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';

/// Envía el carrito como pedido (RF-14, M14). El servidor valida el stock,
/// cobertura, mínimo y calcula precios y total.
class PlaceOrderUseCase {
  const PlaceOrderUseCase(this._repository);

  final CartRepository _repository;

  /// En `enLinea` valida la hora de retiro (o que esté abierto/sin pausa si
  /// es «lo antes posible»). En `domicilio` exige sucursal abierta sin pausa,
  /// dirección elegida y cotización vigente disponible, y nunca envía hora
  /// programada.
  Future<Result<PlacedOrder>> call(
    Cart cart,
    OrderMode mode, {
    DateTime? pickupAt,
    PickupInfo pickup = const PickupInfo(),
    int? direccionId,
    DeliveryQuote? quote,
    DateTime? now,
  }) async {
    if (cart.isEmpty) return Failed(ValidationFailure(MessageCode.cartEmpty));
    final current = now ?? DateTime.now();
    if (mode == OrderMode.enLinea) {
      final problem = PickupRules.validate(
        pickupAt,
        now: current,
        info: pickup,
      );
      if (problem != null) return Failed(ValidationFailure(problem));
      return _repository.placeOrder(cart, mode, pickupAt: pickupAt);
    }
    if (mode == OrderMode.domicilio) {
      if (!pickup.isOpenNow) {
        return Failed(ValidationFailure(MessageCode.deliveryBranchClosed));
      }
      if (pickup.isPausedAt(current)) {
        return Failed(ValidationFailure(MessageCode.deliveryBranchPaused));
      }
      if (direccionId == null) {
        return Failed(ValidationFailure(MessageCode.deliveryAddressRequired));
      }
      final branchId = cart.sucursalId;
      if (quote == null ||
          branchId == null ||
          !quote.matches(
            sucursalId: branchId,
            direccionId: direccionId,
            subtotal: cart.total,
          )) {
        return Failed(ValidationFailure(MessageCode.deliveryQuoteRequired));
      }
      if (!quote.disponible) {
        return Failed(ValidationFailure(MessageCode.deliveryUnavailable));
      }
      return _repository.placeOrder(cart, mode, direccionId: direccionId);
    }
    return _repository.placeOrder(cart, mode);
  }
}
