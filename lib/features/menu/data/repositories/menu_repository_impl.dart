import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/data/datasources/menu_remote_datasource.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/domain/repositories/menu_repository.dart';

class MenuRepositoryImpl implements MenuRepository, MenuCacheStatus {
  const MenuRepositoryImpl(this._remote);

  final MenuRemoteDataSource _remote;

  @override
  Future<Result<List<Category>>> getCategories(int branchId) =>
      _guard(() => _remote.getCategories(branchId));

  @override
  Future<Result<List<Product>>> getProducts(int branchId) =>
      _guard(() => _remote.getProducts(branchId));

  @override
  bool isBranchOffline(int branchId) => _remote.isBranchOffline(branchId);

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
