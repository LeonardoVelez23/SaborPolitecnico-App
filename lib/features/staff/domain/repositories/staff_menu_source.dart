import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/take_order_product.dart';

/// Menú de la sucursal para tomar pedidos de mesa (RF-56). Lo implementa la
/// app con el feature `menu` (`app/di`): un feature no importa a otro.
abstract interface class StaffMenuSource {
  Future<Result<List<TakeOrderProduct>>> load(int sucursalId);
}
