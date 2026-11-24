import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';

/// Pedidos del personal. Con [withPayments] (solo caja) une a cada pedido
/// su pago, para saber qué falta cobrar.
class GetStaffOrdersUseCase {
  const GetStaffOrdersUseCase(this._repository);

  final StaffRepository _repository;

  Future<Result<List<StaffOrder>>> call({required bool withPayments}) async {
    if (!withPayments) return _repository.getOrders();
    final (ordersResult, paymentsResult) = await (
      _repository.getOrders(),
      _repository.getPayments(),
    ).wait;
    switch ((ordersResult, paymentsResult)) {
      case (Success(value: final orders), Success(value: final payments)):
        final byOrder = {for (final p in payments) p.orderId: p};
        return Success([for (final o in orders) o.withPayment(byOrder[o.id])]);
      case (Failed(:final failure), _) || (_, Failed(:final failure)):
        return Failed(failure);
    }
  }
}
