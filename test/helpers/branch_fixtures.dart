import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';
import 'package:sabor_politecnico/features/branches/domain/repositories/branches_repository.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_usecases.dart';

const principal = Branch(
  id: 1,
  nombre: 'Principal',
  direccion: 'Campus ESPAM',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
);

const norte = Branch(
  id: 2,
  nombre: 'Norte',
  direccion: 'Av. Norte',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: false,
  telefono: '0999999999',
);

/// Repositorio en memoria: [branches] y la sucursal guardada.
class FakeBranchesRepository implements BranchesRepository {
  FakeBranchesRepository({
    this.branches = const [principal],
    this.savedId,
    this.failure,
    this.recommendations = const [],
    this.recommendFailure,
  });

  List<Branch> branches;
  int? savedId;
  Failure? failure;
  List<BranchRecommendation> recommendations;
  Failure? recommendFailure;

  /// Consultas recibidas por `recommendBranches` (texto y ubicación).
  final List<(String, GeoPoint?)> recommendCalls = [];

  @override
  Future<Result<List<Branch>>> getBranches() async =>
      failure != null ? Failed(failure!) : Success(branches);

  @override
  Future<Result<List<BranchRecommendation>>> recommendBranches(
    String query, {
    GeoPoint? location,
  }) async {
    recommendCalls.add((query, location));
    return recommendFailure != null
        ? Failed(recommendFailure!)
        : Success(recommendations);
  }

  @override
  Future<int?> getSavedBranchId() async => savedId;

  @override
  Future<void> saveBranchId(int id) async => savedId = id;
}

/// Casos de uso con [FakeBranchesRepository].
(LoadBranchesUseCase, SaveBranchUseCase) branchUseCases(
  FakeBranchesRepository repository,
) => (LoadBranchesUseCase(repository), SaveBranchUseCase(repository));
