import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

enum MenuStatus { loading, ready, failure }

class MenuState extends Equatable {
  const MenuState({
    this.status = MenuStatus.loading,
    this.categories = const [],
    this.products = const [],
    this.selectedCategoryId,
    this.fromOfflineCache = false,
    this.error,
  });

  final MenuStatus status;
  final List<Category> categories;
  final List<Product> products;

  /// `null` = todas las categorías.
  final int? selectedCategoryId;

  /// `true` cuando el catálogo se muestra desde la caché sin red (solo lectura).
  final bool fromOfflineCache;
  final Failure? error;

  List<Product> get visibleProducts => selectedCategoryId == null
      ? products
      : products.where((p) => p.categoriaId == selectedCategoryId).toList();

  MenuState copyWith({
    MenuStatus? status,
    List<Category>? categories,
    List<Product>? products,
    int? Function()? selectedCategoryId,
    bool? fromOfflineCache,
    Failure? Function()? error,
  }) => MenuState(
    status: status ?? this.status,
    categories: categories ?? this.categories,
    products: products ?? this.products,
    selectedCategoryId: selectedCategoryId != null
        ? selectedCategoryId()
        : this.selectedCategoryId,
    fromOfflineCache: fromOfflineCache ?? this.fromOfflineCache,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [
    status,
    categories,
    products,
    selectedCategoryId,
    fromOfflineCache,
    error,
  ];
}
