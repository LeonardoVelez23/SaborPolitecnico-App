import 'package:sabor_politecnico/core/utils/search_text.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';

/// Reglas puras de la lista de productos del personal (RF-99).
abstract final class StaffCatalogRules {
  /// Agotados primero y luego por nombre, para encontrarlos de inmediato.
  static List<StaffProduct> sorted(Iterable<StaffProduct> products) =>
      products.toList()..sort((a, b) {
        if (a.disponible != b.disponible) return a.disponible ? 1 : -1;
        return normalizeSearchText(
          a.nombre,
        ).compareTo(normalizeSearchText(b.nombre));
      });

  /// Productos cuyo nombre o categoría contiene [query], sin distinguir
  /// mayúsculas ni tildes. Una búsqueda vacía los devuelve todos.
  static List<StaffProduct> filtered(
    Iterable<StaffProduct> products,
    String query,
  ) {
    final needle = normalizeSearchText(query);
    if (needle.isEmpty) return products.toList();
    return [
      for (final p in products)
        if (normalizeSearchText(p.nombre).contains(needle) ||
            normalizeSearchText(p.categoria).contains(needle))
          p,
    ];
  }
}
