import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/addresses/domain/address_rules.dart';
import 'package:sabor_politecnico/features/addresses/domain/entities/address_input.dart';
import 'package:sabor_politecnico/features/addresses/domain/repositories/addresses_repository.dart';

class UpdateAddressUseCase {
  const UpdateAddressUseCase(this._repository);

  final AddressesRepository _repository;

  Future<Result<DeliveryAddress>> call(int id, AddressInput input) async {
    final problem = AddressRules.validateInput(input);
    if (problem != null) return Failed(ValidationFailure(problem));
    return _repository.updateAddress(
      id,
      AddressInput(
        alias: input.alias.trim(),
        calle: input.calle.trim(),
        referencia: AddressRules.cleanReference(input.referencia),
        latitud: input.latitud,
        longitud: input.longitud,
      ),
    );
  }
}
