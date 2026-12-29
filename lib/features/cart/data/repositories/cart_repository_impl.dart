import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(this._remote);

  final CartRemoteDataSource _remote;

  @override
  Future<Result<PlacedOrder>> placeOrder(
    Cart cart,
    OrderMode mode, {
    DateTime? pickupAt,
    int? direccionId,
  }) async {
    try {
      return Success(
        await _remote.placeOrder(
          cart,
          mode,
          pickupAt: pickupAt,
          direccionId: direccionId,
        ),
      );
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<DeliveryQuote>> quoteDelivery({
    required int sucursalId,
    required int direccionId,
    required double subtotal,
  }) async {
    try {
      return Success(
        await _remote.quoteDelivery(
          sucursalId: sucursalId,
          direccionId: direccionId,
          subtotal: subtotal,
        ),
      );
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<Cart>> loadCart() async {
    try {
      return Success(await _remote.getCart());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<void>> saveCart(Cart cart) async {
    try {
      await _remote.saveCart(cart);
      return const Success(null);
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
