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
}

class MenuRemoteDataSourceImpl implements MenuRemoteDataSource {
  const MenuRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<Category>> getCategories(int branchId) async => _list(
    await _client.get(
      'categorias',
      queryParameters: {'sucursal_id': branchId},
      requiresAuth: false,
    ),
  ).map(CategoryModel.fromJson).toList();

  @override
  Future<List<Product>> getProducts(int branchId) async => _list(
    await _client.get(
      'productos',
      queryParameters: {'sucursal_id': branchId},
      requiresAuth: false,
    ),
  ).map(ProductModel.fromJson).toList();

  List<Map<String, dynamic>> _list(Object? data) {
    if (data is List) return data.whereType<Map<String, dynamic>>().toList();
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }
}
