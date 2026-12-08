import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';

class MenuViewModel extends Cubit<MenuState> {
  MenuViewModel(this._getMenu) : super(const MenuState());

  final GetMenuUseCase _getMenu;

  /// Sucursal cuyo menú se muestra (RF-38).
  int? _branchId;

  /// Sucursal actualmente cargada en el menú.
  int? get branchId => _branchId;

  int _loadToken = 0;
  bool _loading = false;
  bool _pendingSilentReload = false;

  /// Muestra el menú de otra sucursal: empieza de cero (otras categorías).
  Future<void> showBranch(int branchId) async {
    if (branchId == _branchId && state.status != MenuStatus.failure) return;
    _branchId = branchId;
    _pendingSilentReload = false;
    emit(const MenuState());
    await load();
  }

  /// Recarga productos y categorías en segundo plano (p. ej. al recibir un
  /// aviso FCM `tipo == 'catalogo'`, al volver la app a primer plano o al
  /// regresar a la pestaña Menú) sin mostrar indicadores ni errores al usuario.
  ///
  /// Con [force] = `true` (aviso FCM), si ya hay una recarga en curso se
  /// programa una adicional al terminar para no perder el cambio recién
  /// confirmado en el servidor.
  Future<void> reloadSilently({bool force = false}) async {
    if (_branchId == null) return;
    if (_loading) {
      if (force) _pendingSilentReload = true;
      return;
    }
    await load(silent: true);
  }

  /// Carga el menú de la sucursal elegida. Si ya hay datos (deslizar para
  /// actualizar), se mantienen en pantalla mientras llega la respuesta.
  Future<void> load({bool silent = false}) async {
    final branchId = _branchId;
    if (branchId == null) return;
    final token = ++_loadToken;
    _loading = true;
    if (!silent && state.products.isEmpty) {
      emit(state.copyWith(status: MenuStatus.loading, error: () => null));
    }
    final result = await _getMenu(branchId);
    // Llegó tarde: mientras tanto se eligió otra sucursal o empezó otra carga.
    if (isClosed || branchId != _branchId || token != _loadToken) return;
    _loading = false;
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
            fromOfflineCache: value.fromOfflineCache,
            error: () => null,
          ),
        );
      case Failed(:final failure):
        if (!silent || state.status != MenuStatus.ready) {
          emit(
            state.copyWith(
              // Con datos previos se sigue mostrando el menú; el error se avisa.
              status: state.products.isEmpty ? MenuStatus.failure : null,
              error: () => failure,
            ),
          );
        }
    }
    if (_pendingSilentReload && !isClosed && branchId == _branchId) {
      _pendingSilentReload = false;
      await load(silent: true);
    }
  }

  void selectCategory(int? categoryId) => emit(
    state.copyWith(selectedCategoryId: () => categoryId, onlyFavorites: false),
  );

  void selectFavorites() =>
      emit(state.copyWith(selectedCategoryId: () => null, onlyFavorites: true));

  void setQuery(String query) {
    if (query == state.query) return;
    emit(state.copyWith(query: query));
  }

  void clearQuery() => setQuery('');
}
