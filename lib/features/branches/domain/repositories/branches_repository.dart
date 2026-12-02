import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

abstract interface class BranchesRepository {
  /// Sucursales activas de restaurantes activos.
  Future<Result<List<Branch>>> getBranches();

  /// Última sucursal elegida en este teléfono, si hay.
  Future<int?> getSavedBranchId();

  Future<void> saveBranchId(int id);
}
