import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

abstract interface class OrdersRepository {
  /// Pedidos del cliente de la sesión, del más reciente al más antiguo.
  Future<Result<List<Order>>> getMyOrders();
}
