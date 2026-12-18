import 'package:sabor_politecnico/core/utils/result.dart';

abstract interface class StaffCatalogRepository {
  /// Marca el producto como disponible o agotado
  /// (`PATCH /productos/:id/estado`).
  Future<Result<void>> setAvailability(
    int productId, {
    required bool available,
  });
}
