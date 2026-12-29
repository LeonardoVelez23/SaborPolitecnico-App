import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/addresses/domain/entities/address_input.dart';

/// Contrato del repositorio de direcciones de entrega del cliente.
abstract interface class AddressesRepository {
  Future<Result<List<DeliveryAddress>>> getAddresses();

  Future<Result<DeliveryAddress>> createAddress(AddressInput input);

  Future<Result<DeliveryAddress>> updateAddress(int id, AddressInput input);

  Future<Result<void>> deleteAddress(int id);
}
