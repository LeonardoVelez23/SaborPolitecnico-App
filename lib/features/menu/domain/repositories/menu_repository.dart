import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

abstract interface class MenuRepository {
  Future<Result<List<Category>>> getCategories();

  Future<Result<List<Product>>> getProducts();
}
