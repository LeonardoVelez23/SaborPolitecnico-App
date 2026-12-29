import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';

abstract interface class CartRepository {
  /// Crea el pedido con el contenido del carrito (RF-14, M14). [pickupAt] es
  /// la hora de retiro programada (solo `en línea`); [direccionId] es la
  /// dirección de entrega (solo `domicilio`).
  Future<Result<PlacedOrder>> placeOrder(
    Cart cart,
    OrderMode mode, {
    DateTime? pickupAt,
    int? direccionId,
  });

  /// Cotiza el envío a domicilio para la sucursal, dirección y subtotal dados.
  Future<Result<DeliveryQuote>> quoteDelivery({
    required int sucursalId,
    required int direccionId,
    required double subtotal,
  });

  /// Carrito guardado en el servidor, con los datos vigentes del producto.
  Future<Result<Cart>> loadCart();

  /// Reemplaza el carrito guardado en el servidor.
  Future<Result<void>> saveCart(Cart cart);
}
