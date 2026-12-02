import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/repositories/branches_repository.dart';

/// Sucursales y la que corresponde mostrar al abrir la app (RF-37).
class BranchChoice {
  const BranchChoice({required this.branches, this.selected});

  final List<Branch> branches;

  /// La última elegida si sigue activa; si no hay y existe una sola, esa.
  /// `null`: el cliente debe elegir.
  final Branch? selected;
}

class LoadBranchesUseCase {
  const LoadBranchesUseCase(this._repository);

  final BranchesRepository _repository;

  Future<Result<BranchChoice>> call() async {
    final result = await _repository.getBranches();
    switch (result) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(value: final branches):
        final savedId = await _repository.getSavedBranchId();
        final saved = branches.where((b) => b.id == savedId).firstOrNull;
        return Success(
          BranchChoice(
            branches: branches,
            selected: saved ?? (branches.length == 1 ? branches.single : null),
          ),
        );
    }
  }
}

/// Recuerda la sucursal elegida en este teléfono.
class SaveBranchUseCase {
  const SaveBranchUseCase(this._repository);

  final BranchesRepository _repository;

  Future<void> call(Branch branch) => _repository.saveBranchId(branch.id);
}
