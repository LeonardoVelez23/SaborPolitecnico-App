import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/search_text.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

enum MenuStatus { loading, ready, failure }

class MenuState extends Equatable {
  const MenuState({
    this.status = MenuStatus.loading,
    this.categories = const [],
    this.products = const [],
    this.selectedCategoryId,
    this.onlyFavorites = false,
    this.query = '',
    this.fromOfflineCache = false,
    this.error,
  });

  final MenuStatus status;
  final List<Category> categories;
  final List<Product> products;

  /// `null` = todas las categorías.
  final int? selectedCategoryId;

  /// `true` cuando está activo el chip «Favoritos» del menú.
  final bool onlyFavorites;

  /// Texto de búsqueda local por nombre y descripción.
  final String query;

  /// `true` cuando el catálogo se muestra desde la caché sin red (solo lectura).
  final bool fromOfflineCache;
  final Failure? error;

  /// `true` cuando hay texto de búsqueda (ignorando espacios).
  bool get hasQuery => normalizeSearchText(query).isNotEmpty;

  /// Productos que coinciden con [query] (sin tildes ni mayúsculas) en todas
  /// las categorías del menú actual.
  List<Product> get queryMatchedProducts {
    final normalized = normalizeSearchText(query);
    if (normalized.isEmpty) return products;
    return products.where((p) => _matchesQuery(p, normalized)).toList();
  }

  /// Productos visibles tras aplicar [query] y el chip activo (favoritos con
  /// [favoriteProductIds] o la categoría elegida).
  List<Product> visibleProductsFor(Set<int> favoriteProductIds) {
    final matched = queryMatchedProducts;
    if (onlyFavorites) {
      return matched.where((p) => favoriteProductIds.contains(p.id)).toList();
    }
    if (selectedCategoryId != null) {
      return matched.where((p) => p.categoriaId == selectedCategoryId).toList();
    }
    return matched;
  }

  /// Productos visibles por búsqueda y categoría (sin filtrar por favoritos
  /// externos).
  List<Product> get visibleProducts => visibleProductsFor(const <int>{});

  static bool _matchesQuery(Product product, String normalizedQuery) {
    if (normalizeSearchText(product.nombre).contains(normalizedQuery)) {
      return true;
    }
    final description = product.descripcion;
    if (description == null || description.isEmpty) return false;
    return normalizeSearchText(description).contains(normalizedQuery);
  }

  MenuState copyWith({
    MenuStatus? status,
    List<Category>? categories,
    List<Product>? products,
    int? Function()? selectedCategoryId,
    bool? onlyFavorites,
    String? query,
    bool? fromOfflineCache,
    Failure? Function()? error,
  }) => MenuState(
    status: status ?? this.status,
    categories: categories ?? this.categories,
    products: products ?? this.products,
    selectedCategoryId: selectedCategoryId != null
        ? selectedCategoryId()
        : this.selectedCategoryId,
    onlyFavorites: onlyFavorites ?? this.onlyFavorites,
    query: query ?? this.query,
    fromOfflineCache: fromOfflineCache ?? this.fromOfflineCache,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [
    status,
    categories,
    products,
    selectedCategoryId,
    onlyFavorites,
    query,
    fromOfflineCache,
    error,
  ];
}
