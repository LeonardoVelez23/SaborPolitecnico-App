import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';

/// Estado de filtros y selección activa en la pantalla «Locales».
class LocationsState extends Equatable {
  const LocationsState({
    this.onlyOpen = false,
    this.restaurantId,
    this.searchQuery = '',
    this.selectedBranchId,
    this.recommendations = const [],
    this.recommendationsQuery = '',
  });

  final bool onlyOpen;
  final int? restaurantId;
  final String searchQuery;

  /// Sucursal cuya tarjeta flotante está abierta sobre el mapa (`null` = cerrada).
  final int? selectedBranchId;

  /// Recomendados del servidor para [recommendationsQuery] (vacío: no hay
  /// sección). Nunca reemplazan el filtro local.
  final List<BranchRecommendation> recommendations;
  final String recommendationsQuery;

  bool get hasActiveFilters =>
      onlyOpen || restaurantId != null || searchQuery.trim().isNotEmpty;

  LocationsState copyWith({
    bool? onlyOpen,
    int? Function()? restaurantId,
    String? searchQuery,
    int? Function()? selectedBranchId,
    List<BranchRecommendation>? recommendations,
    String? recommendationsQuery,
  }) => LocationsState(
    onlyOpen: onlyOpen ?? this.onlyOpen,
    restaurantId: restaurantId != null ? restaurantId() : this.restaurantId,
    searchQuery: searchQuery ?? this.searchQuery,
    selectedBranchId: selectedBranchId != null
        ? selectedBranchId()
        : this.selectedBranchId,
    recommendations: recommendations ?? this.recommendations,
    recommendationsQuery: recommendationsQuery ?? this.recommendationsQuery,
  );

  @override
  List<Object?> get props => [
    onlyOpen,
    restaurantId,
    searchQuery,
    selectedBranchId,
    recommendations,
    recommendationsQuery,
  ];
}
