import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_orders_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/start_card_payment_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_state.dart';

/// Mis pedidos (RF-26) con actualización en vivo (RF-27): mientras haya
/// pedidos en curso y la app esté en primer plano, consulta cada
/// [interval]. Si todos están entregados o cancelados, deja de consultar.
class OrdersViewModel extends Cubit<OrdersState> {
  OrdersViewModel(
    this._getMyOrders,
    this._startCardPayment, {
    this.interval = const Duration(seconds: 3),
  }) : super(const OrdersState());

  final GetMyOrdersUseCase _getMyOrders;
  final StartCardPaymentUseCase _startCardPayment;
  final Duration interval;

  Timer? _timer;
  bool _paused = false;
  Future<void>? _inFlight;
  int? _awaitingPayment;

  /// Carga Mis pedidos. Si ya hay una carga en curso, espera esa misma.
  Future<void> load() =>
      _inFlight ??= _load().whenComplete(() => _inFlight = null);

  Future<void> _load() async {
    _timer?.cancel();
    if (state.orders.isEmpty && state.status != OrdersStatus.loading) {
      emit(const OrdersState());
    }
    final result = await _getMyOrders();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => OrdersState(
        status: OrdersStatus.ready,
        orders: value,
        payingOrderId: state.payingOrderId,
      ),
      Failed(:final failure) => OrdersState(
        status: state.orders.isEmpty ? OrdersStatus.failure : state.status,
        orders: state.orders,
        error: failure,
        payingOrderId: state.payingOrderId,
      ),
    });
    _schedule();
  }

  /// Pide a Payphone la página de pago con tarjeta (RF-22). La vista la
  /// abre en el navegador; al volver se muestra el resultado del pago.
  Future<Result<Uri>> startCardPayment(int orderId) async {
    emit(_withPaying(orderId));
    final result = await _startCardPayment(orderId);
    if (!isClosed) emit(_withPaying(null));
    return result;
  }

  /// Se abrió la página de pago del pedido: al volver a la app (por el
  /// enlace de retorno o cerrando la pestaña) se muestra el resultado.
  void awaitPaymentReturn(int orderId) => _awaitingPayment = orderId;

  /// Pedido cuyo pago se esperaba, una sola vez (luego queda vacío).
  int? takeAwaitedPayment() {
    final id = _awaitingPayment;
    _awaitingPayment = null;
    return id;
  }

  OrdersState _withPaying(int? orderId) => OrdersState(
    status: state.status,
    orders: state.orders,
    error: state.error,
    payingOrderId: orderId,
  );

  /// La app pasó a segundo plano: no consultar.
  void pause() {
    _paused = true;
    _timer?.cancel();
  }

  /// La app volvió: actualizar enseguida.
  void resume() {
    if (!_paused) return;
    _paused = false;
    unawaited(load());
  }

  void _schedule() {
    _timer?.cancel();
    if (_paused || isClosed || !state.hasActive) return;
    _timer = Timer(interval, load);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
