import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/cart/data/models/cart_model.dart';
import 'package:sabor_politecnico/features/cart/data/models/placed_order_model.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';

abstract interface class CartRemoteDataSource {
  Future<PlacedOrder> placeOrder(
    Cart cart,
    OrderMode mode, {
    DateTime? pickupAt,
  });

  Future<Cart> getCart();

  Future<Cart> saveCart(Cart cart);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  const CartRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  /// El cliente sale del token; fecha, hora, precios y total los pone el
  /// servidor (RN-07, RN-19).
  @override
  Future<PlacedOrder> placeOrder(
    Cart cart,
    OrderMode mode, {
    DateTime? pickupAt,
  }) async => PlacedOrderModel.fromJson(
    await _client.post(
      'pedidos',
      data: {
        'modalidad': mode.apiValue,
        // Solo los pedidos en línea llevan hora; ausente = lo antes posible.
        if (pickupAt != null && mode == OrderMode.enLinea)
          'hora_retiro': pickupAt.toUtc().toIso8601String(),
        'detalles': [
          for (final item in cart.items)
            {
              'producto_id': item.product.id,
              'cantidad': item.cantidad,
              'nota': ?item.nota,
            },
        ],
      },
    ),
  );

  @override
  Future<Cart> getCart() async =>
      CartModel.fromJson(await _client.get('carrito'));

  @override
  Future<Cart> saveCart(Cart cart) async => CartModel.fromJson(
    await _client.put('carrito', data: CartModel.toJson(cart)),
  );
}
