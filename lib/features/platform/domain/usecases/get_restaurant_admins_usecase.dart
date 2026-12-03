import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

/// Administradores (`admin_restaurante`) de un restaurante.
class GetRestaurantAdminsUseCase {
  const GetRestaurantAdminsUseCase(this._repository);

  final PlatformRepository _repository;

  Future<Result<List<RestaurantAdmin>>> call(int restaurantId) =>
      _repository.getAdmins(restaurantId);
}
