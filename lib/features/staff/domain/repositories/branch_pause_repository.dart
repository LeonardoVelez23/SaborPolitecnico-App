import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';

abstract interface class BranchPauseRepository {
  /// Pausa vigente de la sucursal (`GET /sucursales/:id`).
  Future<Result<BranchPause>> get(int sucursalId);

  /// Pausa los pedidos durante [minutes] (`PUT /sucursales/:id/pausa`).
  Future<Result<void>> pause(int sucursalId, int minutes, {String? reason});

  /// Reanuda los pedidos (`DELETE /sucursales/:id/pausa`).
  Future<Result<void>> resume(int sucursalId);
}
