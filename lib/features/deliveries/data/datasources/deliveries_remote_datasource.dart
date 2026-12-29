import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/deliveries/data/models/delivery_order_model.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';

abstract interface class DeliveriesRemoteDataSource {
  Future<DeliveriesBoard> getDeliveries();

  Future<void> takeDelivery(int orderId);

  Future<void> markOnTheWay(int orderId);

  Future<void> completeDelivery(
    int orderId, {
    required String pickupCode,
    required bool cashCollected,
  });
}

class DeliveriesRemoteDataSourceImpl implements DeliveriesRemoteDataSource {
  const DeliveriesRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<DeliveriesBoard> getDeliveries() async =>
      DeliveryOrderModel.boardFromJson(await _client.get('entregas'));

  @override
  Future<void> takeDelivery(int orderId) =>
      _client.post('entregas/$orderId/tomar');

  @override
  Future<void> markOnTheWay(int orderId) =>
      _client.post('entregas/$orderId/en-camino');

  @override
  Future<void> completeDelivery(
    int orderId, {
    required String pickupCode,
    required bool cashCollected,
  }) => _client.post(
    'entregas/$orderId/entregar',
    data: {
      'codigo_retiro': pickupCode,
      if (cashCollected) 'cobro_efectivo': true,
    },
  );
}
