import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/repositories/orders_repository.dart';

/// Mis pedidos (RF-26): los que siguen en curso primero, luego el resto;
/// dentro de cada grupo, el más reciente arriba.
class GetMyOrdersUseCase {
  const GetMyOrdersUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<List<Order>>> call() async {
    final result = await _repository.getMyOrders();
    if (result case Success(:final value)) {
      final sorted = [...value]
        ..sort((a, b) {
          if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
          return b.id.compareTo(a.id);
        });
      return Success(sorted);
    }
    return result;
  }
}
