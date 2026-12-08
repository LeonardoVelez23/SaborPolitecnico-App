import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';

/// Productos de la sucursal con su estado (RF-99). Lo implementa la app con
/// el feature `menu` (`app/di`): un feature no importa a otro.
abstract interface class StaffCatalogSource {
  Future<Result<List<StaffProduct>>> load(int sucursalId);
}
