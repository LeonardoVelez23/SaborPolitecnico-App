import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/membership_rules.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurants_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_state.dart';

/// Lista de restaurantes y membresías del superadmin.
class RestaurantsViewModel extends Cubit<RestaurantsState> {
  RestaurantsViewModel(this._getRestaurants) : super(const RestaurantsState());

  final GetRestaurantsUseCase _getRestaurants;

  bool _loading = false;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    final result = await _getRestaurants();
    _loading = false;
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(status: RestaurantsStatus.ready, restaurants: value),
        );
      case Failed(:final failure):
        // Si ya había lista se conserva; solo la primera carga muestra error.
        if (state.status != RestaurantsStatus.ready) {
          emit(
            state.copyWith(status: RestaurantsStatus.failure, failure: failure),
          );
        }
    }
  }

  /// Tocar el mismo filtro otra vez vuelve a «Todos».
  void toggleFilter(RestaurantFilter filter) => emit(
    state.copyWith(
      filter: state.filter == filter ? RestaurantFilter.all : filter,
    ),
  );

  void setFilter(RestaurantFilter filter) =>
      emit(state.copyWith(filter: filter));

  void setQuery(String query) => emit(state.copyWith(query: query));
}
