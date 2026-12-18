import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/staff_catalog_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_catalog_repository.dart';

class StaffCatalogRepositoryImpl implements StaffCatalogRepository {
  const StaffCatalogRepositoryImpl(this._remote);

  final StaffCatalogRemoteDataSource _remote;

  @override
  Future<Result<void>> setAvailability(
    int productId, {
    required bool available,
  }) async {
    try {
      await _remote.setAvailability(productId, available: available);
      return const Success(null);
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
