import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/data/models/payment_record_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/payment_record.dart';

abstract interface class OrdersRemoteDataSource {
  Future<List<Order>> getMyOrders();

  Future<Uri> startCardPayment(int orderId);

  Future<List<PaymentRecord>> getMyPayments();

  Future<int> rateOrder(int orderId, int stars);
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

  @override
  Future<List<PaymentRecord>> getMyPayments() async =>
      PaymentRecordModel.listFromJson(await _client.get('pagos/mios'));

  @override
  Future<int> rateOrder(int orderId, int stars) async {
    final data = await _client.post(
      'pedidos/$orderId/calificacion',
      data: {'estrellas': stars},
    );
    final saved = data is Map ? data['estrellas'] : null;
    return saved is int && saved >= 1 && saved <= 5 ? saved : stars;
  }
}
