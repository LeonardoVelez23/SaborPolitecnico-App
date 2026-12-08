import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';

abstract interface class BranchesRepository {
  /// Sucursales activas de restaurantes activos.
  Future<Result<List<Branch>>> getBranches();

  /// Hasta 10 sucursales recomendadas para [query] (2 a 60 caracteres).
  Future<Result<List<BranchRecommendation>>> recommendBranches(
    String query, {
    GeoPoint? location,
  });

  /// Última sucursal elegida en este teléfono, si hay.
  Future<int?> getSavedBranchId();

  Future<void> saveBranchId(int id);
}
