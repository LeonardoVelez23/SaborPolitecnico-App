import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/menu/data/models/menu_models.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

abstract interface class MenuRemoteDataSource {
  /// Las de la sucursal [branchId] (`?sucursal_id=`).
  Future<List<Category>> getCategories(int branchId);

  Future<List<Product>> getProducts(int branchId);

  /// `true` si la última carga de categorías o productos de [branchId]
  /// provino de la caché sin red (sin revalidar).
  bool isBranchOffline(int branchId);
}

class MenuRemoteDataSourceImpl implements MenuRemoteDataSource {
  MenuRemoteDataSourceImpl(this._client);

  final ApiClient _client;
  final Map<int, bool> _categoriesOffline = {};
  final Map<int, bool> _productsOffline = {};

  @override
  Future<List<Category>> getCategories(int branchId) async {
    final response = await _client.getWithMeta(
      'categorias',
      queryParameters: {'sucursal_id': branchId},
      requiresAuth: false,
    );
    _categoriesOffline[branchId] = response.fromOfflineCache;
    return _list(response.data).map(CategoryModel.fromJson).toList();
  }

  @override
  Future<List<Product>> getProducts(int branchId) async {
    final response = await _client.getWithMeta(
      'productos',
      queryParameters: {'sucursal_id': branchId},
      requiresAuth: false,
    );
    _productsOffline[branchId] = response.fromOfflineCache;
    return _list(response.data).map(ProductModel.fromJson).toList();
  }

  @override
  bool isBranchOffline(int branchId) =>
      (_categoriesOffline[branchId] ?? false) ||
      (_productsOffline[branchId] ?? false);

  List<Map<String, dynamic>> _list(Object? data) {
    if (data is List) return data.whereType<Map<String, dynamic>>().toList();
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }
}
