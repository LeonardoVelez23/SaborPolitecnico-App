import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/change_order_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/charge_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_staff_orders_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/new_order_alerts.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_state.dart';

/// Pedidos del personal: los comparten Pedidos, Cocina, Listos y Mesas. Se
/// recargan cada [refreshInterval] mientras la app está en primer plano.
class StaffOrdersViewModel extends Cubit<StaffOrdersState> {
  StaffOrdersViewModel(
    this._getOrders,
    this._changeStatus,
    this._charge,
    this.actor, {
    this.refreshInterval = const Duration(seconds: 10),
    DateTime Function()? now,
    this.alerts,
  }) : _now = now ?? DateTime.now,
       super(const StaffOrdersState());

  final GetStaffOrdersUseCase _getOrders;
  final ChangeOrderStatusUseCase _changeStatus;
  final ChargeOrderUseCase _charge;
  final StaffActor actor;

  /// Aviso sonoro de pedidos nuevos (RF-101); `null` en las pruebas.
  final NewOrderAlerts? alerts;

  /// Cero: sin recarga automática (pruebas).
  final Duration refreshInterval;
  final DateTime Function() _now;

  Timer? _timer;
  bool _loading = false;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    final withPayments = actor.role.isCashier;
    final result = await _getOrders(withPayments: withPayments);
    _loading = false;
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: StaffOrdersStatus.ready,
            orders: value,
            failure: () => null,
            paymentsKnown: withPayments,
            updatedAt: _now(),
          ),
        );
        unawaited(alerts?.onOrdersLoaded(value, actor.role));
      case Failed(:final failure):
        // Con datos ya cargados, una recarga fallida no los borra.
        if (state.status != StaffOrdersStatus.ready) {
          emit(
            state.copyWith(
              status: StaffOrdersStatus.failure,
              failure: () => failure,
            ),
          );
        }
    }
  }

  /// Primera carga y recarga periódica.
  void start() {
    unawaited(alerts?.prepare(actor.role));
    unawaited(load());
    resume(reload: false);
  }

  /// La app pasó a segundo plano: deja de recargar.
  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  /// La app volvió: recarga ya y reanuda la recarga periódica.
  void resume({bool reload = true}) {
    _timer?.cancel();
    if (refreshInterval > Duration.zero) {
      _timer = Timer.periodic(refreshInterval, (_) => load());
    }
    if (reload) unawaited(load());
  }

  /// Avanza o cancela [order]. Para entregar un pedido en línea hace falta el
  /// [pickupCode] que dicta el cliente (RF-98).
  Future<bool> changeStatus(
    StaffOrder order,
    StaffOrderStatus to, {
    String? pickupCode,
    bool withoutCode = false,
  }) => _run(
    order,
    () => _changeStatus(
      order,
      to,
      actor,
      pickupCode: pickupCode,
      withoutCode: withoutCode,
    ),
  );

  /// Cobro en caja.
  Future<bool> charge(
    StaffOrder order, {
    required StaffPaymentMethod method,
    String? reference,
  }) => _run(
    order,
    () => _charge(order, actor, method: method, reference: reference),
  );

  void clearActionFailure() {
    if (state.actionFailure != null) {
      emit(state.copyWith(actionFailure: () => null));
    }
  }

  Future<bool> _run(
    StaffOrder order,
    Future<Result<void>> Function() action,
  ) async {
    if (state.busyIds.contains(order.id)) return false;
    emit(
      state.copyWith(
        busyIds: {...state.busyIds, order.id},
        actionFailure: () => null,
      ),
    );
    final result = await action();
    if (isClosed) return false;
    final busy = {...state.busyIds}..remove(order.id);
    switch (result) {
      case Success():
        emit(state.copyWith(busyIds: busy));
        await load();
        return true;
      case Failed(:final failure):
        emit(state.copyWith(busyIds: busy, actionFailure: () => failure));
        return false;
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
