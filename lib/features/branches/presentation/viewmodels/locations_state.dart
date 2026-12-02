import 'package:equatable/equatable.dart';

/// Estado de filtros y selección activa en la pantalla «Locales».
class LocationsState extends Equatable {
  const LocationsState({
    this.onlyOpen = false,
    this.restaurantId,
    this.searchQuery = '',
    this.selectedBranchId,
  });

  final bool onlyOpen;
  final int? restaurantId;
  final String searchQuery;

  /// Sucursal cuya tarjeta flotante está abierta sobre el mapa (`null` = cerrada).
  final int? selectedBranchId;

  bool get hasActiveFilters =>
      onlyOpen || restaurantId != null || searchQuery.trim().isNotEmpty;

  LocationsState copyWith({
    bool? onlyOpen,
    int? Function()? restaurantId,
    String? searchQuery,
    int? Function()? selectedBranchId,
  }) => LocationsState(
    onlyOpen: onlyOpen ?? this.onlyOpen,
    restaurantId: restaurantId != null ? restaurantId() : this.restaurantId,
    searchQuery: searchQuery ?? this.searchQuery,
    selectedBranchId: selectedBranchId != null
        ? selectedBranchId()
        : this.selectedBranchId,
  );

  @override
  List<Object?> get props => [
    onlyOpen,
    restaurantId,
    searchQuery,
    selectedBranchId,
  ];
}
