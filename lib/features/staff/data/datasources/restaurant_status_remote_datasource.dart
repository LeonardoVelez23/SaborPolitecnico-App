import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/staff/data/models/restaurant_status_model.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/restaurant_status.dart';

abstract interface class RestaurantStatusRemoteDataSource {
  Future<RestaurantStatus> getStatus();
}

class RestaurantStatusRemoteDataSourceImpl
    implements RestaurantStatusRemoteDataSource {
  const RestaurantStatusRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<RestaurantStatus> getStatus() async => RestaurantStatusModel.fromJson(
    await _client.get('restaurantes/mio/estado'),
  );
}
