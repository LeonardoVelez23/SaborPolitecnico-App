import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/take_order_product.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_menu_source.dart';

/// Menú de la sucursal para la toma de pedido, agrupable por categoría.
class GetTakeOrderMenuUseCase {
  const GetTakeOrderMenuUseCase(this._source);

  final StaffMenuSource _source;

  Future<Result<List<TakeOrderProduct>>> call(int sucursalId) =>
      _source.load(sucursalId);
}
