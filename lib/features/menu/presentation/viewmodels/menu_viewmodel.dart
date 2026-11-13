import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';

class MenuViewModel extends Cubit<MenuState> {
  MenuViewModel(this._getMenu) : super(const MenuState());

  final GetMenuUseCase _getMenu;

  /// Carga el menú. Si ya hay datos (deslizar para actualizar), se mantienen
  /// en pantalla mientras llega la respuesta.
  Future<void> load() async {
    if (state.products.isEmpty) {
      emit(
        state.copyWith(status: MenuStatus.loading, errorMessage: () => null),
      );
    }
    final result = await _getMenu();
    if (isClosed) return;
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
            errorMessage: () => null,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            // Con datos previos se sigue mostrando el menú; el error se avisa.
            status: state.products.isEmpty ? MenuStatus.failure : null,
            errorMessage: () => failure.message,
          ),
        );
    }
  }

  void selectCategory(int? categoryId) =>
      emit(state.copyWith(selectedCategoryId: () => categoryId));
}
