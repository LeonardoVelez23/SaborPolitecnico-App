import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/nearest_branch.dart';

enum BranchStatus { loading, ready, failure }

class BranchState extends Equatable {
  const BranchState({
    this.status = BranchStatus.loading,
    this.branches = const [],
    this.selected,
    this.error,
    this.distances = const {},
    this.userLocation,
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

  /// Última ubicación conocida del cliente en memoria (para el mapa de
  /// Locales). Nunca se guarda ni se envía.
  final GeoPoint? userLocation;

  /// La sucursal elegida por cercanía al iniciar la sesión.
  final Branch? nearestAssigned;

  /// Sucursal más cercana según [distances]; `null` sin ubicación o sin
  /// sucursales con coordenadas.
  Branch? get nearest => nearestBranch(branches, distances);

  BranchState copyWith({
    BranchStatus? status,
    List<Branch>? branches,
    Branch? Function()? selected,
    Failure? Function()? error,
    Map<int, double>? distances,
    GeoPoint? Function()? userLocation,
  }) => BranchState(
    status: status ?? this.status,
    branches: branches ?? this.branches,
    selected: selected != null ? selected() : this.selected,
    error: error != null ? error() : this.error,
    distances: distances ?? this.distances,
    userLocation: userLocation != null ? userLocation() : this.userLocation,
    nearestAssigned: nearestAssigned,
  );

  @override
  List<Object?> get props => [
    status,
    branches,
    selected,
    error,
    distances,
    userLocation,
    nearestAssigned,
  ];
}
