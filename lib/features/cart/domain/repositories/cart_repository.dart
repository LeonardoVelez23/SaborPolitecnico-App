import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';

abstract interface class CartRepository {
  /// Crea el pedido con el contenido del carrito (RF-14). [pickupAt] es la
  /// hora de retiro programada; `null` = lo antes posible.
  Future<Result<PlacedOrder>> placeOrder(
    Cart cart,
    OrderMode mode, {
    DateTime? pickupAt,
  });

  /// Carrito guardado en el servidor, con los datos vigentes del producto.
  Future<Result<Cart>> loadCart();

  /// Reemplaza el carrito guardado en el servidor.
  Future<Result<void>> saveCart(Cart cart);
}
