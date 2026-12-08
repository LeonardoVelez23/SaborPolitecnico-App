import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_catalog_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_catalog_source.dart';

/// Lista los productos de la sucursal con su estado.
class GetStaffProductsUseCase {
  const GetStaffProductsUseCase(this._source);

  final StaffCatalogSource _source;

  Future<Result<List<StaffProduct>>> call(int sucursalId) =>
      _source.load(sucursalId);
}

/// Marca un producto como disponible o agotado.
class SetProductAvailabilityUseCase {
  const SetProductAvailabilityUseCase(this._repository);

  final StaffCatalogRepository _repository;

  Future<Result<void>> call(int productId, {required bool available}) =>
      _repository.setAvailability(productId, available: available);
}
