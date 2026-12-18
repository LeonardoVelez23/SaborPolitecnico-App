import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/membership_rules.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_admins_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_branches_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/reactivate_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/renew_membership_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/set_membership_expiry_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/suspend_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_state.dart';

/// Detalle de un restaurante con las acciones de membresía y estado.
class RestaurantDetailViewModel extends Cubit<RestaurantDetailState> {
  RestaurantDetailViewModel(
    this._getRestaurant,
    this._getBranches,
    this._renew,
    this._setExpiry,
    this._suspend,
    this._reactivate,
    this._getAdmins, {
    required this.restaurantId,
    this.onChanged,
    this.now = DateTime.now,
  }) : super(const RestaurantDetailState());

  final int restaurantId;

  /// Reloj (inyectable en pruebas).
  final DateTime Function() now;

  /// Avisa que algo cambió en el servidor (la lista debe recargarse).
  final VoidCallback? onChanged;

  final GetRestaurantUseCase _getRestaurant;
  final GetRestaurantBranchesUseCase _getBranches;
  final RenewMembershipUseCase _renew;
  final SetMembershipExpiryUseCase _setExpiry;
  final SuspendRestaurantUseCase _suspend;
  final ReactivateRestaurantUseCase _reactivate;
  final GetRestaurantAdminsUseCase _getAdmins;

  bool _loading = false;

  /// Fecha que quedaría al renovar [months] meses (misma regla del servidor).
  DateTime? previewRenewal(int months) {
    final restaurant = state.restaurant;
    if (restaurant == null) return null;
    return renewedExpiry(restaurant.venceEn, ecuadorToday(now()), months);
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    final results = await Future.wait([
      _getRestaurant(restaurantId),
      _getBranches(restaurantId),
      _getAdmins(restaurantId),
    ]);
    _loading = false;
    if (isClosed) return;
    final restaurantResult = results[0] as Result<Restaurant>;
    final branchesResult = results[1] as Result<List<PlatformBranch>>;
    final adminsResult = results[2] as Result<List<RestaurantAdmin>>;
    switch (restaurantResult) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: RestaurantDetailStatus.ready,
            restaurant: value,
            branches: switch (branchesResult) {
              Success(:final value) => value,
              Failed() => state.branches,
            },
            branchesFailed: branchesResult is Failed,
            admins: switch (adminsResult) {
              Success(:final value) => value,
              Failed() => state.admins,
            },
            adminsFailed: adminsResult is Failed,
          ),
        );
      case Failed(:final failure):
        if (state.status != RestaurantDetailStatus.ready) {
          emit(
            state.copyWith(
              status: RestaurantDetailStatus.failure,
              failure: failure,
            ),
          );
        } else {
          emit(state.copyWith(actionFailure: failure));
        }
    }
  }

  /// Algo cambió desde otra pantalla (editar datos, sucursal o
  /// administrador nuevos): avisa a la lista y recarga el detalle.
  Future<void> changed() {
    onChanged?.call();
    return load();
  }

  /// Devuelve qué pasó con el estado (reactivado, sigue suspendido o sin
  /// cambio) o `null` si falló.
  Future<MembershipChangeOutcome?> renew(int months) =>
      _runMembership(() => _renew(restaurantId, months));

  /// `null` quita la fecha de vencimiento. Mismo resultado que [renew].
  Future<MembershipChangeOutcome?> changeExpiry(DateTime? date) =>
      _runMembership(() => _setExpiry(restaurantId, date));

  Future<bool> suspend({String? reason}) =>
      _run(() => _suspend(restaurantId, reason: reason));

  Future<bool> reactivate() => _run(() => _reactivate(restaurantId));

  Future<bool> _run(Future<Result<Restaurant>> Function() action) async =>
      await _runMembership(action) != null;

  Future<MembershipChangeOutcome?> _runMembership(
    Future<Result<Restaurant>> Function() action,
  ) async {
    if (state.busy) return null;
    final before = state.restaurant;
    emit(state.copyWith(busy: true));
    final result = await action();
    if (isClosed) return null;
    switch (result) {
      case Success(:final value):
        onChanged?.call();
        emit(state.copyWith(busy: false));
        // Recarga completa tras cada acción (datos y sucursales al día).
        await load();
        return before == null
            ? MembershipChangeOutcome.unchanged
            : membershipChangeOutcome(before, value);
      case Failed(:final failure):
        emit(state.copyWith(busy: false, actionFailure: failure));
        return null;
    }
  }
}
