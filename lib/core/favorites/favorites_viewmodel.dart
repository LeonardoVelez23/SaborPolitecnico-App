import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/favorites/favorites_repository.dart';
import 'package:sabor_politecnico/core/favorites/favorites_state.dart';

/// Gestiona los favoritos locales de productos y sucursales del teléfono.
class FavoritesViewModel extends Cubit<FavoritesState> {
  FavoritesViewModel(this._repository) : super(const FavoritesState());

  final FavoritesRepository _repository;

  /// Carga los favoritos guardados en el dispositivo.
  Future<void> load() async {
    final results = await Future.wait([
      _repository.getFavoriteProducts(),
      _repository.getFavoriteBranches(),
    ]);
    if (isClosed) return;
    emit(
      state.copyWith(
        productIds: Set<int>.unmodifiable(results[0]),
        branchIds: Set<int>.unmodifiable(results[1]),
        loaded: true,
      ),
    );
  }

  /// Alterna un producto en favoritos y devuelve `true` si quedó guardado o
  /// `false` si se quitó.
  Future<bool> toggleProduct(int productId) async {
    final added = !state.productIds.contains(productId);
    await setProductFavorite(productId, favorite: added);
    return added;
  }

  /// Establece explícitamente si [productId] está en favoritos (útil para
  /// «Deshacer»).
  Future<void> setProductFavorite(
    int productId, {
    required bool favorite,
  }) async {
    final next = {...state.productIds};
    if (favorite) {
      next.add(productId);
    } else {
      next.remove(productId);
    }
    if (!isClosed) {
      emit(state.copyWith(productIds: Set<int>.unmodifiable(next)));
    }
    await _repository.saveFavoriteProducts(next);
  }

  /// Alterna una sucursal en favoritos y devuelve `true` si quedó guardada o
  /// `false` si se quitó.
  Future<bool> toggleBranch(int branchId) async {
    final added = !state.branchIds.contains(branchId);
    await setBranchFavorite(branchId, favorite: added);
    return added;
  }

  /// Establece explícitamente si [branchId] está en favoritos (útil para
  /// «Deshacer»).
  Future<void> setBranchFavorite(
    int branchId, {
    required bool favorite,
  }) async {
    final next = {...state.branchIds};
    if (favorite) {
      next.add(branchId);
    } else {
      next.remove(branchId);
    }
    if (!isClosed) {
      emit(state.copyWith(branchIds: Set<int>.unmodifiable(next)));
    }
    await _repository.saveFavoriteBranches(next);
  }
}
