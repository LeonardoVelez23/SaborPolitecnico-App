import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/domain/delivery_rules.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/complete_delivery_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/get_deliveries_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/mark_delivery_on_the_way_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/take_delivery_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_state.dart';

/// Resultado detallado de un intento de completar una entrega.
enum DeliverOutcome {
  delivered,
  invalidCode,
  wrongCode,
  blocked,
  alreadyPaid,
  cashRequired,
  busy,
  error,
}

class DeliverAttempt extends Equatable {
  const DeliverAttempt(this.outcome, {this.failure});

  final DeliverOutcome outcome;
  final Failure? failure;

  bool get isSuccess => outcome == DeliverOutcome.delivered;

  @override
  List<Object?> get props => [outcome, failure];
}

/// Estado y acciones de la pantalla «Entregas» del repartidor (M14, fase 1).
///
/// Recarga cada [refreshInterval] mientras la app está en primer plano.
/// Privacidad (RN-93): dirección y teléfono viven solo en memoria y se quitan
/// del estado al entregar o cerrar sesión ([clear]).
class DeliveriesViewModel extends Cubit<DeliveriesState> {
  DeliveriesViewModel(
    this._getDeliveries,
    this._takeDelivery,
    this._markOnTheWay,
    this._completeDelivery, {
    this.refreshInterval = const Duration(seconds: 10),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const DeliveriesState());

  final GetDeliveriesUseCase _getDeliveries;
  final TakeDeliveryUseCase _takeDelivery;
  final MarkDeliveryOnTheWayUseCase _markOnTheWay;
  final CompleteDeliveryUseCase _completeDelivery;

  /// Cero: sin recarga automática (pruebas).
  final Duration refreshInterval;
  final DateTime Function() _now;

  Timer? _timer;
  bool _loading = false;
  int _request = 0;

  /// Recarga periódica: no hace nada si ya hay una en curso.
  Future<void> load() async {
    if (_loading) return;
    await _reload();
  }

  /// Recarga aunque haya otra en curso y descarta la respuesta de esa: se
  /// pidió antes de la acción y devolvería, por ejemplo, un pedido ya
  /// entregado con la dirección y el teléfono del cliente (RN-93).
  Future<void> _reload() async {
    final request = ++_request;
    _loading = true;
    final result = await _getDeliveries();
    if (isClosed || request != _request) return;
    _loading = false;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: DeliveriesStatus.ready,
            mias: value.mias,
            disponibles: value.disponibles,
            failure: () => null,
            offline: false,
            updatedAt: _now(),
          ),
        );
      case Failed(:final failure):
        if (state.status == DeliveriesStatus.ready) {
          // Conserva la lista previa y avisa si se perdió la conexión.
          emit(
            state.copyWith(
              offline: failure is NetworkFailure ? true : state.offline,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: DeliveriesStatus.failure,
              failure: () => failure,
              offline: failure is NetworkFailure,
            ),
          );
        }
    }
  }

  /// Primera carga y recarga periódica.
  void start() {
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

  /// Toma una entrega disponible. En conflicto 409 guarda el mensaje del
  /// servidor y recarga la lista.
  Future<bool> take(int orderId) async {
    if (state.busyIds.contains(orderId)) return false;
    emit(
      state.copyWith(
        busyIds: {...state.busyIds, orderId},
        actionFailure: () => null,
      ),
    );
    final result = await _takeDelivery(orderId);
    if (isClosed) return false;
    final busy = {...state.busyIds}..remove(orderId);
    switch (result) {
      case Success():
        emit(state.copyWith(busyIds: busy));
        await _reload();
        return true;
      case Failed(:final failure):
        emit(state.copyWith(busyIds: busy, actionFailure: () => failure));
        if (DeliveryRules.isTakeConflict(failure)) {
          await _reload();
        }
        return false;
    }
  }

  /// Marca una entrega propia en `listo` como `en camino`.
  Future<bool> markOnTheWay(int orderId) async {
    if (state.busyIds.contains(orderId)) return false;
    emit(
      state.copyWith(
        busyIds: {...state.busyIds, orderId},
        actionFailure: () => null,
      ),
    );
    final result = await _markOnTheWay(orderId);
    if (isClosed) return false;
    final busy = {...state.busyIds}..remove(orderId);
    switch (result) {
      case Success():
        emit(state.copyWith(busyIds: busy));
        await _reload();
        return true;
      case Failed(:final failure):
        emit(state.copyWith(busyIds: busy, actionFailure: () => failure));
        return false;
    }
  }

  /// Completa una entrega con código de 4 dígitos y, si corresponde, cobro en
  /// efectivo. Al entregar, elimina de inmediato el pedido (y sus datos
  /// personales) del estado antes de recargar.
  Future<DeliverAttempt> complete(
    DeliveryOrder order, {
    required String pickupCode,
    required bool cashCollected,
  }) async {
    if (state.busyIds.contains(order.id)) {
      return const DeliverAttempt(DeliverOutcome.busy);
    }
    emit(
      state.copyWith(
        busyIds: {...state.busyIds, order.id},
        actionFailure: () => null,
      ),
    );
    final result = await _completeDelivery(
      order.id,
      pickupCode: pickupCode,
      cashCollected: cashCollected,
    );
    if (isClosed) return const DeliverAttempt(DeliverOutcome.error);
    final busy = {...state.busyIds}..remove(order.id);
    switch (result) {
      case Success():
        // Privacidad (RN-93): dirección y teléfono salen del estado al instante.
        emit(
          state.copyWith(
            busyIds: busy,
            mias: [
              for (final item in state.mias)
                if (item.id != order.id) item,
            ],
            disponibles: [
              for (final item in state.disponibles)
                if (item.id != order.id) item,
            ],
          ),
        );
        await _reload();
        return const DeliverAttempt(DeliverOutcome.delivered);
      case Failed(:final failure):
        if (failure is ValidationFailure) {
          emit(state.copyWith(busyIds: busy));
          return DeliverAttempt(DeliverOutcome.invalidCode, failure: failure);
        }
        if (DeliveryRules.isCodeBlocked(failure)) {
          emit(
            state.copyWith(
              busyIds: busy,
              mias: _updateMine(
                order.id,
                (item) => item.copyWith(codigoBloqueado: true),
              ),
            ),
          );
          await _reload();
          return DeliverAttempt(DeliverOutcome.blocked, failure: failure);
        }
        if (DeliveryRules.isAlreadyPaidConflict(failure)) {
          emit(
            state.copyWith(
              busyIds: busy,
              mias: _updateMine(
                order.id,
                (item) => item.copyWith(pagado: true),
              ),
            ),
          );
          await _reload();
          return DeliverAttempt(DeliverOutcome.alreadyPaid, failure: failure);
        }
        if (DeliveryRules.isCashRequiredConflict(failure)) {
          emit(
            state.copyWith(
              busyIds: busy,
              mias: _updateMine(
                order.id,
                (item) => item.copyWith(pagado: false),
              ),
            ),
          );
          await _reload();
          return DeliverAttempt(DeliverOutcome.cashRequired, failure: failure);
        }
        emit(state.copyWith(busyIds: busy));
        final outcome = DeliveryRules.isWrongCode(failure)
            ? DeliverOutcome.wrongCode
            : DeliverOutcome.error;
        return DeliverAttempt(outcome, failure: failure);
    }
  }

  void clearActionFailure() {
    if (state.actionFailure != null) {
      emit(state.copyWith(actionFailure: () => null));
    }
  }

  /// Borra las entregas y los datos personales del estado (al cerrar sesión).
  void clear() {
    _timer?.cancel();
    _timer = null;
    // Una carga en curso no debe volver a llenar el estado.
    _request++;
    _loading = false;
    if (!isClosed) {
      emit(const DeliveriesState());
    }
  }

  List<DeliveryOrder> _updateMine(
    int orderId,
    DeliveryOrder Function(DeliveryOrder item) update,
  ) => [
    for (final item in state.mias) item.id == orderId ? update(item) : item,
  ];

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
