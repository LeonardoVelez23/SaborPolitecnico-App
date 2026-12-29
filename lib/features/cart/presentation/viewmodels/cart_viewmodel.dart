import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/reorder.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/cart_sync_usecases.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';

/// Carrito (RF-13) y envío del pedido (RF-14). Vive mientras hay sesión (lo
/// crea la barra inferior) y se guarda en el servidor: al abrir la app se
/// recupera, y cada cambio se guarda poco después ([saveDelay]). El servidor
/// lo vacía al crear el pedido.
class CartViewModel extends Cubit<CartState> {
  CartViewModel(
    this._placeOrder,
    this._loadCart,
    this._saveCart, {
    this.saveDelay = const Duration(milliseconds: 500),
    this.retryDelay = const Duration(seconds: 10),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const CartState());

  final DateTime Function() _clock;

  final PlaceOrderUseCase _placeOrder;
  final LoadCartUseCase _loadCart;
  final SaveCartUseCase _saveCart;

  /// Espera tras el último cambio antes de guardarlo (agrupa toques seguidos).
  final Duration saveDelay;

  /// Espera para reintentar si el guardado falló (p. ej. sin conexión).
  final Duration retryDelay;

  Timer? _saveTimer;
  Future<void>? _saving;

  /// Hay cambios locales que el servidor todavía no tiene.
  bool _dirty = false;

  /// Ya se leyó el carrito del servidor. Mientras no, guardar borraría lo
  /// que tenía: antes se lee y se combina.
  bool _synced = false;

  /// Lee el carrito guardado. Si el cliente ya agregó algo mientras tanto,
  /// lo combina con lo guardado (lo local manda) y lo guarda.
  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final result = await _loadCart();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        _synced = true;
        if (_dirty) {
          emit(
            state.copyWith(cart: state.cart.mergedWith(value), loading: false),
          );
          _scheduleSave(saveDelay);
        } else {
          emit(state.copyWith(cart: value, loading: false));
        }
      case Failed():
        emit(state.copyWith(loading: false));
    }
  }

  void add(CartProduct product) => _edit(state.cart.add(product));

  void setQuantity(CartProduct product, int cantidad) =>
      _edit(state.cart.setQuantity(product, cantidad));

  void remove(int productId) => _edit(state.cart.remove(productId));

  void clear() => _edit(const Cart());

  /// Nota de un producto del carrito (vacía = sin nota), hasta 140
  /// caracteres.
  void setNote(int productId, String? nota) =>
      _edit(state.cart.setNote(productId, nota));

  void selectMode(OrderMode mode) =>
      emit(state.copyWith(mode: mode, error: () => null));

  /// Hora de retiro programada; `null` vuelve a «lo antes posible».
  void selectPickup(DateTime? pickupAt) =>
      emit(state.copyWith(pickupAt: () => pickupAt, error: () => null));

  /// «Pedir de nuevo»: pone [items] en el carrito (sumándolos si ya hay de la
  /// misma sucursal; [replace] lo vacía antes) y deja el resumen [notice].
  void applyReorder(
    List<ReorderItem> items,
    ReorderNotice notice, {
    bool replace = false,
  }) {
    var cart = replace ? const Cart() : state.cart;
    for (final item in items) {
      cart = cart.setQuantity(
        item.product,
        cart.quantityOf(item.product.id) + item.cantidad,
      );
      if (item.nota != null) cart = cart.setNote(item.product.id, item.nota);
    }
    _edit(cart);
    emit(state.copyWith(reorderNotice: () => notice));
  }

  void dismissReorderNotice() =>
      emit(state.copyWith(reorderNotice: () => null));

  /// [pickup] trae lo que se sabe de la sucursal para validar la hora o la
  /// pausa; [direccionId] y [quote] aplican cuando la modalidad es domicilio.
  Future<void> placeOrder({
    PickupInfo pickup = const PickupInfo(),
    int? direccionId,
    DeliveryQuote? quote,
  }) async {
    if (state.isSubmitting) return;
    emit(
      state.copyWith(
        status: CartStatus.submitting,
        error: () => null,
        placedOrder: () => null,
      ),
    );
    // Un guardado pendiente o en curso no debe llegar después del pedido
    // (volvería a llenar el carrito que el servidor vació).
    _saveTimer?.cancel();
    await _saving;
    final result = await _placeOrder(
      state.cart,
      state.mode,
      pickupAt: state.pickupAt,
      pickup: pickup,
      direccionId: direccionId,
      quote: quote,
      now: _clock(),
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        _dirty = false;
        emit(
          CartState(
            mode: state.mode,
            status: CartStatus.placed,
            placedOrder: value,
          ),
        );
      case Failed(:final failure):
        emit(state.copyWith(status: CartStatus.failure, error: () => failure));
        if (_dirty) _scheduleSave(saveDelay);
    }
  }

  void _edit(Cart next) {
    if (state.isSubmitting) return;
    emit(
      state.copyWith(cart: next, status: CartStatus.editing, error: () => null),
    );
    _dirty = true;
    _scheduleSave(saveDelay);
  }

  void _scheduleSave(Duration delay) {
    _saveTimer?.cancel();
    _saveTimer = Timer(delay, () => _saving = _save());
  }

  Future<void> _save() async {
    if (!_dirty || isClosed || state.isSubmitting) return;
    if (!_synced) {
      // No se pudo leer al inicio: se lee ahora y se combina.
      final loaded = await _loadCart();
      if (isClosed) return;
      if (loaded case Success(:final value)) {
        _synced = true;
        emit(state.copyWith(cart: state.cart.mergedWith(value)));
      } else {
        _scheduleSave(retryDelay);
        return;
      }
    }
    _dirty = false;
    final result = await _saveCart(state.cart);
    if (isClosed) return;
    if (result is Failed) {
      _dirty = true;
      _scheduleSave(retryDelay);
    }
  }

  @override
  Future<void> close() {
    _saveTimer?.cancel();
    return super.close();
  }
}
