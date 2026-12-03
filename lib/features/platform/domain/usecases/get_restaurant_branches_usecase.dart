import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

class GetRestaurantBranchesUseCase {
  const GetRestaurantBranchesUseCase(this._repository);

  final PlatformRepository _repository;

  Future<Result<List<PlatformBranch>>> call(int restaurantId) =>
      _repository.getBranches(restaurantId);
}
