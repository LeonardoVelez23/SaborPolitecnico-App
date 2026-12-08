import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/utils/search_text.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_schedule_status.dart';

export 'package:sabor_politecnico/core/utils/search_text.dart'
    show normalizeSearchText;

/// Restaurante disponible para los chips de filtro de la pantalla Locales.
class RestaurantOption extends Equatable {
  const RestaurantOption({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Lista de restaurantes distintos ordenados alfabéticamente por nombre.
List<RestaurantOption> distinctRestaurants(List<Branch> branches) {
  final byId = <int, String>{};
  for (final branch in branches) {
    byId.putIfAbsent(branch.restauranteId, () => branch.restauranteNombre);
  }
  final options =
      [
        for (final entry in byId.entries)
          RestaurantOption(id: entry.key, name: entry.value),
      ]..sort(
        (a, b) =>
            normalizeSearchText(a.name).compareTo(normalizeSearchText(b.name)),
      );
  return options;
}

/// Filtra y ordena sucursales para la pantalla Locales:
/// - Filtros: solo favoritos, abiertos ahora, por restaurante y búsqueda en
///   restaurante, sucursal o dirección.
/// - Orden: primero los abiertos; dentro de cada grupo (abiertos/cerrados),
///   primero los favoritos, y luego por distancia ascendente si hay ubicación
///   o alfabéticamente por nombre si no hay ubicación.
List<Branch> filterAndSortLocations(
  List<Branch> branches, {
  Map<int, double> distances = const {},
  bool onlyOpen = false,
  bool onlyFavorites = false,
  Set<int> favoriteIds = const {},
  int? restaurantId,
  String searchQuery = '',
  DateTime? now,
}) {
  final normalizedQuery = normalizeSearchText(searchQuery);
  final openById = <int, bool>{
    for (final b in branches) b.id: branchScheduleStatus(b, now: now).isOpen,
  };

  final filtered = <Branch>[
    for (final branch in branches)
      if ((!onlyOpen || openById[branch.id]!) &&
          (!onlyFavorites || favoriteIds.contains(branch.id)) &&
          (restaurantId == null || branch.restauranteId == restaurantId) &&
          (normalizedQuery.isEmpty || _matchesQuery(branch, normalizedQuery)))
        branch,
  ];

  final hasDistances = distances.isNotEmpty;
  String sortKey(Branch b) =>
      normalizeSearchText('${b.restauranteNombre} ${b.nombre}');

  filtered.sort((a, b) {
    final openA = openById[a.id]!;
    final openB = openById[b.id]!;
    if (openA != openB) return openA ? -1 : 1;

    final favA = favoriteIds.contains(a.id);
    final favB = favoriteIds.contains(b.id);
    if (favA != favB) return favA ? -1 : 1;

    if (hasDistances) {
      final distA = distances[a.id] ?? double.infinity;
      final distB = distances[b.id] ?? double.infinity;
      final distCmp = distA.compareTo(distB);
      if (distCmp != 0) return distCmp;
    }

    final nameCmp = sortKey(a).compareTo(sortKey(b));
    if (nameCmp != 0) return nameCmp;
    return a.id.compareTo(b.id);
  });

  return filtered;
}

bool _matchesQuery(Branch branch, String normalizedQuery) {
  return normalizeSearchText(
        branch.restauranteNombre,
      ).contains(normalizedQuery) ||
      normalizeSearchText(branch.nombre).contains(normalizedQuery) ||
      normalizeSearchText(branch.direccion).contains(normalizedQuery);
}

/// Texto corto que se muestra debajo de un pin en el mapa.
///
/// Si un restaurante tiene varias sucursales usa el nombre de la sucursal
/// (p. ej. "Centro", "Campus"); si solo tiene una, usa el del restaurante.
String branchMapLabel(
  Branch branch, {
  required bool multipleBranchesInRestaurant,
  int maxLength = 18,
}) {
  final raw = multipleBranchesInRestaurant
      ? branch.nombre
      : branch.restauranteNombre;
  return truncateMapLabel(raw, maxLength: maxLength);
}

/// Recorta [text] a [maxLength] caracteres terminando en `…` si excede el tope.
String truncateMapLabel(String text, {int maxLength = 18}) {
  final trimmed = text.trim();
  if (trimmed.length <= maxLength) return trimmed;
  if (maxLength <= 1) return '…';
  return '${trimmed.substring(0, maxLength - 1).trimRight()}…';
}

/// Inicial del restaurante para el marcador con identidad.
String restaurantInitial(Branch branch) {
  final trimmed = branch.restauranteNombre.trim();
  if (trimmed.isEmpty) return 'S';
  return trimmed.substring(0, 1).toUpperCase();
}
