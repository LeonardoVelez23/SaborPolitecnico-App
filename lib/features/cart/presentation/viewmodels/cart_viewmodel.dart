import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';

/// Carrito (RF-13) y envío del pedido (RF-14). Vive mientras hay sesión:
/// lo crea la barra inferior, así que al cerrar sesión se vacía.
class CartViewModel extends Cubit<CartState> {
  CartViewModel(this._placeOrder) : super(const CartState());

  final PlaceOrderUseCase _placeOrder;

  void add(CartProduct product) => _edit(state.cart.add(product));

  void setQuantity(CartProduct product, int cantidad) =>
      _edit(state.cart.setQuantity(product, cantidad));

  void remove(int productId) => _edit(state.cart.remove(productId));

  void clear() => _edit(const Cart());

  void selectMode(OrderMode mode) => emit(state.copyWith(mode: mode));

  Future<void> placeOrder() async {
    if (state.isSubmitting) return;
    emit(
      state.copyWith(
        status: CartStatus.submitting,
        error: () => null,
        placedOrder: () => null,
      ),
    );
    final result = await _placeOrder(state.cart, state.mode);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => CartState(
        mode: state.mode,
        status: CartStatus.placed,
        placedOrder: value,
      ),
      Failed(:final failure) => state.copyWith(
        status: CartStatus.failure,
        error: () => failure,
      ),
    });
  }

  void _edit(Cart next) {
    if (state.isSubmitting) return;
    emit(
      state.copyWith(cart: next, status: CartStatus.editing, error: () => null),
    );
  }
}
