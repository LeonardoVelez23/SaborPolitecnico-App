import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

abstract interface class MenuRepository {
  /// Categorías de la sucursal [branchId].
  Future<Result<List<Category>>> getCategories(int branchId);

  /// Productos de la sucursal [branchId].
  Future<Result<List<Product>>> getProducts(int branchId);
}

/// Capacidad opcional de un [MenuRepository] para indicar si la última carga
/// de una sucursal provino de la caché sin conexión (sin revalidar).
abstract interface class MenuCacheStatus {
  bool isBranchOffline(int branchId);
}
