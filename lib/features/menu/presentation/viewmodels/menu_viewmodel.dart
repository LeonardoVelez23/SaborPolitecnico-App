import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';

class MenuViewModel extends Cubit<MenuState> {
  MenuViewModel(this._getMenu) : super(const MenuState());

  final GetMenuUseCase _getMenu;

  /// Sucursal cuyo menú se muestra (RF-38).
  int? _branchId;

  /// Muestra el menú de otra sucursal: empieza de cero (otras categorías).
  Future<void> showBranch(int branchId) async {
    if (branchId == _branchId && state.status != MenuStatus.failure) return;
    _branchId = branchId;
    emit(const MenuState());
    await load();
  }

  /// Carga el menú de la sucursal elegida. Si ya hay datos (deslizar para
  /// actualizar), se mantienen en pantalla mientras llega la respuesta.
  Future<void> load() async {
    final branchId = _branchId;
    if (branchId == null) return;
    if (state.products.isEmpty) {
      emit(state.copyWith(status: MenuStatus.loading, error: () => null));
    }
    final result = await _getMenu(branchId);
    // Llegó tarde: mientras tanto se eligió otra sucursal.
    if (isClosed || branchId != _branchId) return;
    switch (result) {
      case Success(:final value):
        final selected = state.selectedCategoryId;
        final stillExists = value.categories.any((c) => c.id == selected);
        emit(
          state.copyWith(
            status: MenuStatus.ready,
            categories: value.categories,
            products: value.products,
            selectedCategoryId: () => stillExists ? selected : null,
            error: () => null,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            // Con datos previos se sigue mostrando el menú; el error se avisa.
            status: state.products.isEmpty ? MenuStatus.failure : null,
            error: () => failure,
          ),
        );
    }
  }

  void selectCategory(int? categoryId) =>
      emit(state.copyWith(selectedCategoryId: () => categoryId));
}
