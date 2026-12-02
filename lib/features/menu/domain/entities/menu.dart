import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

/// Lo que ve el cliente en el menú.
class Menu extends Equatable {
  const Menu({
    required this.categories,
    required this.products,
    this.fromOfflineCache = false,
  });

  /// Solo las categorías que tienen productos para mostrar.
  final List<Category> categories;
  final List<Product> products;

  /// `true` cuando no hubo conexión y el catálogo provino de la caché sin
  /// revalidar precios ni stock con el servidor.
  final bool fromOfflineCache;

  @override
  List<Object?> get props => [categories, products, fromOfflineCache];
}
