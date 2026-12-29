import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';

enum DeliveriesStatus { loading, ready, failure }

class DeliveriesState extends Equatable {
  const DeliveriesState({
    this.status = DeliveriesStatus.loading,
    this.mias = const [],
    this.disponibles = const [],
    this.failure,
    this.offline = false,
    this.busyIds = const {},
    this.actionFailure,
    this.updatedAt,
  });

  final DeliveriesStatus status;
  final List<DeliveryOrder> mias;
  final List<DeliveryOrder> disponibles;

  /// Error de la primera carga (sin lista previa que mostrar).
  final Failure? failure;

  /// Sin conexión al recargar: se conserva la lista anterior con un aviso.
  final bool offline;

  /// Pedidos con una acción en curso (evita doble envío).
  final Set<int> busyIds;

  /// Error de la última acción (tomar, salir a entregar) para mostrarlo.
  final Failure? actionFailure;

  /// Momento de la última carga: calcula «hace cuánto está listo».
  final DateTime? updatedAt;

  bool get isEmpty => mias.isEmpty && disponibles.isEmpty;

  DeliveriesState copyWith({
    DeliveriesStatus? status,
    List<DeliveryOrder>? mias,
    List<DeliveryOrder>? disponibles,
    Failure? Function()? failure,
    bool? offline,
    Set<int>? busyIds,
    Failure? Function()? actionFailure,
    DateTime? updatedAt,
  }) => DeliveriesState(
    status: status ?? this.status,
    mias: mias ?? this.mias,
    disponibles: disponibles ?? this.disponibles,
    failure: failure != null ? failure() : this.failure,
    offline: offline ?? this.offline,
    busyIds: busyIds ?? this.busyIds,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [
    status,
    mias,
    disponibles,
    failure,
    offline,
    busyIds,
    actionFailure,
    updatedAt,
  ];
}
