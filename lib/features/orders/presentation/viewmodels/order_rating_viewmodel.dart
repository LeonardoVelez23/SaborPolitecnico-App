import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/rate_order_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/order_rating_state.dart';

/// Calificación de un pedido entregado (una por pedido).
class OrderRatingViewModel extends Cubit<OrderRatingState> {
  OrderRatingViewModel(this._rateOrder, {required this.orderId})
    : super(const OrderRatingState());

  final RateOrderUseCase _rateOrder;
  final int orderId;

  void select(int stars) {
    if (state.submitting || state.rated != null) return;
    if (stars < RateOrderUseCase.minStars ||
        stars > RateOrderUseCase.maxStars) {
      return;
    }
    emit(state.copyWith(selected: stars, error: () => null));
  }

  /// Envía la calificación; devuelve `true` si el servidor la guardó.
  Future<bool> submit() async {
    final stars = state.selected;
    if (stars == null || !state.canSubmit) return false;
    emit(state.copyWith(submitting: true, error: () => null));
    final result = await _rateOrder(orderId, stars);
    if (isClosed) return result is Success<int>;
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(submitting: false, rated: value));
        return true;
      case Failed(:final failure):
        emit(state.copyWith(submitting: false, error: () => failure));
        return false;
    }
  }
}
