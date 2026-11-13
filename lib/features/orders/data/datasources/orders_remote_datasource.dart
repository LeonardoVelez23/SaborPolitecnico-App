import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

abstract interface class OrdersRemoteDataSource {
  Future<List<Order>> getMyOrders();
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  const OrdersRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<Order>> getMyOrders() async =>
      OrderModel.listFromJson(await _client.get('pedidos/mios'));
}
