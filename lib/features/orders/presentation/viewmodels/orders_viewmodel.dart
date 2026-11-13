import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_orders_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_state.dart';

/// Mis pedidos (RF-26) con actualización en vivo (RF-27): mientras haya
/// pedidos en curso y la app esté en primer plano, consulta cada
/// [interval]. Si todos están entregados o cancelados, deja de consultar.
class OrdersViewModel extends Cubit<OrdersState> {
  OrdersViewModel(
    this._getMyOrders, {
    this.interval = const Duration(seconds: 3),
  }) : super(const OrdersState());

  final GetMyOrdersUseCase _getMyOrders;
  final Duration interval;

  Timer? _timer;
  bool _paused = false;
  bool _loading = false;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _timer?.cancel();
    if (state.orders.isEmpty && state.status != OrdersStatus.loading) {
      emit(const OrdersState());
    }
    final result = await _getMyOrders();
    _loading = false;
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => OrdersState(
        status: OrdersStatus.ready,
        orders: value,
      ),
      Failed(:final failure) => OrdersState(
        status: state.orders.isEmpty ? OrdersStatus.failure : state.status,
        orders: state.orders,
        error: failure,
      ),
    });
    _schedule();
  }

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
