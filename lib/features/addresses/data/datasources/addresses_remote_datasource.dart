import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/addresses/data/models/delivery_address_model.dart';
import 'package:sabor_politecnico/features/addresses/domain/entities/address_input.dart';

abstract interface class AddressesRemoteDataSource {
  Future<List<DeliveryAddress>> getAddresses();

  Future<DeliveryAddress> createAddress(AddressInput input);

  Future<DeliveryAddress> updateAddress(int id, AddressInput input);

  Future<void> deleteAddress(int id);
}

class AddressesRemoteDataSourceImpl implements AddressesRemoteDataSource {
  const AddressesRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<DeliveryAddress>> getAddresses() async =>
      DeliveryAddressModel.listFromJson(await _client.get('direcciones'));

  @override
  Future<DeliveryAddress> createAddress(AddressInput input) async =>
      DeliveryAddressModel.fromJson(
        await _client.post(
          'direcciones',
          data: DeliveryAddressModel.toJson(input),
        ),
      );

  @override
  Future<DeliveryAddress> updateAddress(int id, AddressInput input) async =>
      DeliveryAddressModel.fromJson(
        await _client.put(
          'direcciones/$id',
          data: DeliveryAddressModel.toJson(input),
        ),
      );

  @override
  Future<void> deleteAddress(int id) async {
    await _client.delete('direcciones/$id');
  }
}
