import 'package:sabor_politecnico/core/network/api_client.dart';

abstract interface class DevicesRemoteDataSource {
  Future<void> register({required String token, required String platform});

  Future<void> unregister(String token);
}

class DevicesRemoteDataSourceImpl implements DevicesRemoteDataSource {
  const DevicesRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<void> register({required String token, required String platform}) =>
      _client.put(
        'dispositivos',
        data: {'token': token, 'plataforma': platform},
      );

  @override
  Future<void> unregister(String token) =>
      _client.delete('dispositivos', data: {'token': token});
}
