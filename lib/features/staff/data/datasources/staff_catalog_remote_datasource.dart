import 'package:sabor_politecnico/core/network/api_client.dart';

abstract interface class StaffCatalogRemoteDataSource {
  Future<void> setAvailability(int productId, {required bool available});
}

class StaffCatalogRemoteDataSourceImpl implements StaffCatalogRemoteDataSource {
  const StaffCatalogRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<void> setAvailability(int productId, {required bool available}) =>
      _client.patch(
        'productos/$productId/estado',
        data: {'estado': available ? 'disponible' : 'no disponible'},
      );
}
