import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/menu.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/domain/repositories/menu_repository.dart';

/// Catálogo de una sucursal para el cliente (RF-12, RF-38).
///
/// Oculta los productos marcados como "no disponible" (el personal los
/// retiró del menú); los agotados sí se muestran, sin poder pedirse. Primero
/// van los que se pueden pedir y luego por nombre.
class GetMenuUseCase {
  const GetMenuUseCase(this._repository);

  final MenuRepository _repository;

  Future<Result<Menu>> call(int branchId) async {
    final (categoriesResult, productsResult) = await (
      _repository.getCategories(branchId),
      _repository.getProducts(branchId),
    ).wait;

    final List<Category> categories;
    final List<Product> products;
    switch ((categoriesResult, productsResult)) {
      case (Success(value: final c), Success(value: final p)):
        categories = c;
        products = p;
      case (Failed(:final failure), _) || (_, Failed(:final failure)):
        return Failed(failure);
    }

    final visible = products.where((p) => p.disponible).toList()
      ..sort((a, b) {
        if (a.canOrder != b.canOrder) return a.canOrder ? -1 : 1;
        return a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
      });
    final usedCategories = visible.map((p) => p.categoriaId).toSet();

    final fromOfflineCache = switch (_repository) {
      final MenuCacheStatus status => status.isBranchOffline(branchId),
      _ => false,
    };

    return Success(
      Menu(
        categories: categories
            .where((c) => usedCategories.contains(c.id))
            .toList(),
        products: visible,
        fromOfflineCache: fromOfflineCache,
      ),
    );
  }
}
