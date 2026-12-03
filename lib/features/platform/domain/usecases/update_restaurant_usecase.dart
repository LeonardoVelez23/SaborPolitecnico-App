import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

/// Edita los datos de un restaurante (no toca estado ni membresía).
class UpdateRestaurantUseCase {
  const UpdateRestaurantUseCase(this._repository);

  final PlatformRepository _repository;

  Future<Result<Restaurant>> call(int id, RestaurantInput input) =>
      _repository.updateRestaurant(id, input);
}
