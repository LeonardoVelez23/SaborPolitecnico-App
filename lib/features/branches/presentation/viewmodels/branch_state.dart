import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

enum BranchStatus { loading, ready, failure }

class BranchState extends Equatable {
  const BranchState({
    this.status = BranchStatus.loading,
    this.branches = const [],
    this.selected,
    this.error,
    this.distances = const {},
    this.nearestAssigned,
  });

  final BranchStatus status;
  final List<Branch> branches;

  /// Sucursal cuyo menú se muestra; `null` = falta elegir.
  final Branch? selected;
  final Failure? error;

  /// Distancia en metros desde el teléfono, por id de sucursal. Vacío si no
  /// se conoce la ubicación (no se guarda ni se envía).
  final Map<int, double> distances;

  /// La sucursal elegida por cercanía al iniciar la sesión (para avisar).
  final Branch? nearestAssigned;

  BranchState copyWith({
    BranchStatus? status,
    List<Branch>? branches,
    Branch? Function()? selected,
    Failure? Function()? error,
    Map<int, double>? distances,
  }) => BranchState(
    status: status ?? this.status,
    branches: branches ?? this.branches,
    selected: selected != null ? selected() : this.selected,
    error: error != null ? error() : this.error,
    distances: distances ?? this.distances,
    nearestAssigned: nearestAssigned,
  );

  @override
  List<Object?> get props => [
    status,
    branches,
    selected,
    error,
    distances,
    nearestAssigned,
  ];
}
