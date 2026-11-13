import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/menu/data/models/menu_models.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

abstract interface class MenuRemoteDataSource {
  Future<List<Category>> getCategories();

  Future<List<Product>> getProducts();
}

class MenuRemoteDataSourceImpl implements MenuRemoteDataSource {
  const MenuRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<Category>> getCategories() async => _list(
    await _client.get('categorias', requiresAuth: false),
  ).map(CategoryModel.fromJson).toList();

  @override
  Future<List<Product>> getProducts() async => _list(
    await _client.get('productos', requiresAuth: false),
  ).map(ProductModel.fromJson).toList();

  List<Map<String, dynamic>> _list(Object? data) {
    if (data is List) return data.whereType<Map<String, dynamic>>().toList();
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }
}
