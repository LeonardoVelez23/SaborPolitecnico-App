import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_usecases.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';

/// Sucursal elegida (RF-37). Vive mientras hay sesión: el menú muestra la
/// de [BranchState.selected] y la lista permite cambiarla.
class BranchViewModel extends Cubit<BranchState> {
  BranchViewModel(this._load, this._save) : super(const BranchState());

  final LoadBranchesUseCase _load;
  final SaveBranchUseCase _save;

  /// Carga la lista. La primera vez elige la última usada (o la única);
  /// después conserva la elegida, con sus datos al día.
  Future<void> load() async {
    if (state.branches.isEmpty) {
      emit(state.copyWith(status: BranchStatus.loading, error: () => null));
    }
    final result = await _load();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        final current = state.selected;
        final refreshed = current == null
            ? value.selected
            : value.branches.where((b) => b.id == current.id).firstOrNull;
        emit(
          BranchState(
            status: BranchStatus.ready,
            branches: value.branches,
            selected: refreshed,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: state.branches.isEmpty ? BranchStatus.failure : null,
            error: () => failure,
          ),
        );
    }
  }

  /// Elige [branch] y la recuerda para la próxima vez.
  Future<void> select(Branch branch) async {
    emit(state.copyWith(selected: () => branch));
    await _save(branch);
  }

  /// Elige la sucursal [id] si está en la lista (p. ej. la del carrito
  /// guardado en el servidor). Devuelve si la encontró.
  Future<bool> selectById(int id) async {
    if (state.selected?.id == id) return true;
    final branch = state.branches.where((b) => b.id == id).firstOrNull;
    if (branch == null) return false;
    await select(branch);
    return true;
  }
}
