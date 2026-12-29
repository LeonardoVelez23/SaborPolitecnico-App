import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/addresses/domain/repositories/addresses_repository.dart';

class DeleteAddressUseCase {
  const DeleteAddressUseCase(this._repository);

  final AddressesRepository _repository;

  Future<Result<void>> call(int id) => _repository.deleteAddress(id);
}
