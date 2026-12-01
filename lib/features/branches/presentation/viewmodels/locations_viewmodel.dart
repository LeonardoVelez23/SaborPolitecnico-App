import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_state.dart';

/// Gestiona los filtros rápidos, búsqueda y tarjeta activa de «Locales».
class LocationsViewModel extends Cubit<LocationsState> {
  LocationsViewModel() : super(const LocationsState());

  void toggleOnlyOpen() => emit(state.copyWith(onlyOpen: !state.onlyOpen));

  void toggleRestaurant(int id) => emit(
    state.copyWith(
      restaurantId: () => state.restaurantId == id ? null : id,
    ),
  );

  void setSearchQuery(String query) {
    if (query == state.searchQuery) return;
    emit(state.copyWith(searchQuery: query));
  }

  void clearFilters() => emit(
    state.copyWith(
      onlyOpen: false,
      restaurantId: () => null,
      searchQuery: '',
    ),
  );

  void selectBranch(int? branchId) {
    if (branchId == state.selectedBranchId) return;
    emit(state.copyWith(selectedBranchId: () => branchId));
  }

  void clearSelection() => selectBranch(null);
}
