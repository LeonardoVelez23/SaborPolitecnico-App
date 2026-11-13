import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';

/// Envía el carrito como pedido (RF-14). El servidor valida el stock y
/// calcula precios y total.
class PlaceOrderUseCase {
  const PlaceOrderUseCase(this._repository);

  final CartRepository _repository;

  Future<Result<PlacedOrder>> call(Cart cart, OrderMode mode) async {
    if (cart.isEmpty) return Failed(ValidationFailure(MessageCode.cartEmpty));
    return _repository.placeOrder(cart, mode);
  }
}
