import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';

enum RestaurantDetailStatus { loading, ready, failure }

class RestaurantDetailState extends Equatable {
  const RestaurantDetailState({
    this.status = RestaurantDetailStatus.loading,
    this.restaurant,
    this.branches = const [],
    this.branchesFailed = false,
    this.busy = false,
    this.failure,
    this.actionFailure,
  });

  final RestaurantDetailStatus status;
  final Restaurant? restaurant;
  final List<PlatformBranch> branches;

  /// No se pudieron leer las sucursales (el resto del detalle sí).
  final bool branchesFailed;

  /// Hay una acción en curso (renovar, suspender...).
  final bool busy;

  /// Error de la carga.
  final Failure? failure;

  /// Error de la última acción (lo muestra la vista).
  final Failure? actionFailure;

  RestaurantDetailState copyWith({
    RestaurantDetailStatus? status,
    Restaurant? restaurant,
    List<PlatformBranch>? branches,
    bool? branchesFailed,
    bool? busy,
    Failure? failure,
    Failure? actionFailure,
  }) => RestaurantDetailState(
    status: status ?? this.status,
    restaurant: restaurant ?? this.restaurant,
    branches: branches ?? this.branches,
    branchesFailed: branchesFailed ?? this.branchesFailed,
    busy: busy ?? this.busy,
    failure: failure,
    actionFailure: actionFailure,
  );

  @override
  List<Object?> get props => [
    status,
    restaurant,
    branches,
    branchesFailed,
    busy,
    failure,
    actionFailure,
  ];
}
