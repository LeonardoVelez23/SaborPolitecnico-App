import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

/// Crea el administrador de un restaurante (cargo fijo `admin_restaurante`).
class CreateRestaurantAdminUseCase {
  const CreateRestaurantAdminUseCase(this._repository);

  final PlatformRepository _repository;

  Future<Result<RestaurantAdmin>> call(RestaurantAdminInput input) =>
      _repository.createAdmin(input);
}
