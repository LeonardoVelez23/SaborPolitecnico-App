import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';

abstract interface class CartRepository {
  /// Crea el pedido con el contenido del carrito (RF-14).
  Future<Result<PlacedOrder>> placeOrder(Cart cart, OrderMode mode);
}
