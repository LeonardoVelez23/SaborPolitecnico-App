import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

/// Crea un restaurante (`POST /restaurantes`, solo superadmin).
class CreateRestaurantUseCase {
  const CreateRestaurantUseCase(this._repository);

  final PlatformRepository _repository;

  Future<Result<Restaurant>> call(RestaurantInput input) =>
      _repository.createRestaurant(input);
}
