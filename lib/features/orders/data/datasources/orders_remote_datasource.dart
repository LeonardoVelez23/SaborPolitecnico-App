import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

abstract interface class OrdersRemoteDataSource {
  Future<List<Order>> getMyOrders();

  Future<Uri> startCardPayment(int orderId);
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  const OrdersRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<Order>> getMyOrders() async =>
      OrderModel.listFromJson(await _client.get('pedidos/mios'));

  @override
  Future<Uri> startCardPayment(int orderId) async {
    final data = await _client.post(
      'pagos/payphone/preparar',
      data: {'pedido_id': orderId},
    );
    final url = data is Map ? Uri.tryParse('${data['url']}') : null;
    // Solo páginas seguras: el cliente escribe ahí los datos de su tarjeta.
    if (url == null || url.scheme != 'https') {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    return url;
  }
}
