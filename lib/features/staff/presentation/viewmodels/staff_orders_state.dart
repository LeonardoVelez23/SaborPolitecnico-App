import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';

enum StaffOrdersStatus { loading, ready, failure }

class StaffOrdersState extends Equatable {
  const StaffOrdersState({
    this.status = StaffOrdersStatus.loading,
    this.orders = const [],
    this.failure,
    this.busyIds = const {},
    this.actionFailure,
    this.paymentsKnown = false,
    this.updatedAt,
  });

  final StaffOrdersStatus status;
  final List<StaffOrder> orders;

  /// Error de la primera carga (sin datos que mostrar).
  final Failure? failure;

  /// Pedidos con un cambio en curso (sus botones se desactivan).
  final Set<int> busyIds;

  /// Error del último cambio de estado o cobro, para avisarlo.
  final Failure? actionFailure;

  /// Se conocen los pagos (solo caja los lee).
  final bool paymentsKnown;

  /// Momento de la última carga: con él se calcula el tiempo de espera.
  final DateTime? updatedAt;

  StaffOrdersState copyWith({
    StaffOrdersStatus? status,
    List<StaffOrder>? orders,
    Failure? Function()? failure,
    Set<int>? busyIds,
    Failure? Function()? actionFailure,
    bool? paymentsKnown,
    DateTime? updatedAt,
  }) => StaffOrdersState(
    status: status ?? this.status,
    orders: orders ?? this.orders,
    failure: failure != null ? failure() : this.failure,
    busyIds: busyIds ?? this.busyIds,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    paymentsKnown: paymentsKnown ?? this.paymentsKnown,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [
    status,
    orders,
    failure,
    busyIds,
    actionFailure,
    paymentsKnown,
    updatedAt,
  ];
}
