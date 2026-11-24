import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/take_order_product.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_take_order_menu_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/place_table_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_state.dart';

/// Toma de pedido de una mesa (RF-56): carrito local, no el del cliente.
class TakeOrderViewModel extends Cubit<TakeOrderState> {
  TakeOrderViewModel(
    this._getMenu,
    this._placeOrder, {
    required this.sucursalId,
    required this.tableId,
  }) : super(const TakeOrderState());

  final GetTakeOrderMenuUseCase _getMenu;
  final PlaceTableOrderUseCase _placeOrder;
  final int sucursalId;
  final int tableId;

  Future<void> load() async {
    emit(state.copyWith(status: TakeOrderStatus.loading, failure: () => null));
    final result = await _getMenu(sucursalId);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(status: TakeOrderStatus.ready, products: value));
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: TakeOrderStatus.failure,
            failure: () => failure,
          ),
        );
    }
  }

  void add(TakeOrderProduct product) {
    final current = state.quantityOf(product.id);
    if (current >= product.maxUnits || !_editable) return;
    emit(
      state.copyWith(
        quantities: {...state.quantities, product.id: current + 1},
        failure: () => null,
      ),
    );
  }

  void remove(TakeOrderProduct product) {
    final current = state.quantityOf(product.id);
    if (current == 0 || !_editable) return;
    final next = {...state.quantities};
    if (current == 1) {
      next.remove(product.id);
    } else {
      next[product.id] = current - 1;
    }
    emit(state.copyWith(quantities: next, failure: () => null));
  }

  /// Envía la ronda; al terminar el estado queda en `placed`.
  Future<void> submit() async {
    if (state.status != TakeOrderStatus.ready) return;
    emit(
      state.copyWith(status: TakeOrderStatus.submitting, failure: () => null),
    );
    final result = await _placeOrder(tableId: tableId, items: state.quantities);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(state.copyWith(status: TakeOrderStatus.placed));
      case Failed(:final failure):
        emit(
          state.copyWith(status: TakeOrderStatus.ready, failure: () => failure),
        );
    }
  }

  bool get _editable => state.status == TakeOrderStatus.ready;
}
