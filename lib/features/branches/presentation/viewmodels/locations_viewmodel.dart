import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/recommend_branches_usecase.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_state.dart';

/// Gestiona los filtros rápidos, búsqueda, recomendados y tarjeta activa de
/// «Locales».
///
/// Con 2+ caracteres en el buscador pide recomendados al servidor tras
/// [debounce]; cada texto nuevo cancela la consulta anterior y un error se
/// ignora en silencio (el filtro local sigue funcionando).
class LocationsViewModel extends Cubit<LocationsState> {
  LocationsViewModel({
    this.recommend,
    this.debounce = const Duration(milliseconds: 400),
  }) : super(const LocationsState());

  /// Máximo de recomendados que se muestran.
  static const maxRecommendations = 3;

  final RecommendBranchesUseCase? recommend;
  final Duration debounce;

  Timer? _timer;
  int _token = 0;

  void toggleOnlyOpen() => emit(state.copyWith(onlyOpen: !state.onlyOpen));

  void toggleOnlyFavorites() =>
      emit(state.copyWith(onlyFavorites: !state.onlyFavorites));

  void toggleRestaurant(int id) => emit(
    state.copyWith(restaurantId: () => state.restaurantId == id ? null : id),
  );

  /// [location]: la de la app si ya la tiene en memoria (solo mejora el
  /// puntaje; no se guarda).
  void setSearchQuery(String query, {GeoPoint? location}) {
    if (query == state.searchQuery) return;
    emit(state.copyWith(searchQuery: query));
    _scheduleRecommendations(query.trim(), location);
  }

  void clearFilters() {
    _cancelRecommendations();
    emit(
      state.copyWith(
        onlyOpen: false,
        onlyFavorites: false,
        restaurantId: () => null,
        searchQuery: '',
        recommendations: const [],
        recommendationsQuery: '',
      ),
    );
  }

  void selectBranch(int? branchId) {
    if (branchId == state.selectedBranchId) return;
    emit(state.copyWith(selectedBranchId: () => branchId));
  }

  void clearSelection() => selectBranch(null);

  void _cancelRecommendations() {
    _timer?.cancel();
    _token++;
  }

  void _scheduleRecommendations(String query, GeoPoint? location) {
    _cancelRecommendations();
    final recommend = this.recommend;
    if (recommend == null ||
        query.length < RecommendBranchesUseCase.minLength) {
      if (state.recommendations.isNotEmpty) {
        emit(
          state.copyWith(recommendations: const [], recommendationsQuery: ''),
        );
      }
      return;
    }
    final token = _token;
    _timer = Timer(debounce, () async {
      final result = await recommend(query, location: location);
      if (isClosed || token != _token) return;
      switch (result) {
        case Success(:final value):
          emit(
            state.copyWith(
              recommendations: value.take(maxRecommendations).toList(),
              recommendationsQuery: query,
            ),
          );
        case Failed():
          // Sin aviso: el filtro local sigue funcionando. Se quitan los
          // recomendados de un texto anterior.
          if (state.recommendations.isNotEmpty) {
            emit(
              state.copyWith(
                recommendations: const [],
                recommendationsQuery: '',
              ),
            );
          }
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
