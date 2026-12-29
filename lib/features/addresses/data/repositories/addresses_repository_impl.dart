import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/addresses/data/datasources/addresses_remote_datasource.dart';
import 'package:sabor_politecnico/features/addresses/domain/entities/address_input.dart';
import 'package:sabor_politecnico/features/addresses/domain/repositories/addresses_repository.dart';

class AddressesRepositoryImpl implements AddressesRepository {
  const AddressesRepositoryImpl(this._remote);

  final AddressesRemoteDataSource _remote;

  @override
  Future<Result<List<DeliveryAddress>>> getAddresses() async {
    try {
      return Success(await _remote.getAddresses());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<DeliveryAddress>> createAddress(AddressInput input) async {
    try {
      return Success(await _remote.createAddress(input));
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<DeliveryAddress>> updateAddress(
    int id,
    AddressInput input,
  ) async {
    try {
      return Success(await _remote.updateAddress(id, input));
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<void>> deleteAddress(int id) async {
    try {
      await _remote.deleteAddress(id);
      return const Success(null);
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
