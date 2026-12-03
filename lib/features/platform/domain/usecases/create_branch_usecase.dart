import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

/// Agrega una sucursal a un restaurante (`POST /sucursales`).
class CreateBranchUseCase {
  const CreateBranchUseCase(this._repository);

  final PlatformRepository _repository;

  Future<Result<PlatformBranch>> call(BranchInput input) =>
      _repository.createBranch(input);
}
