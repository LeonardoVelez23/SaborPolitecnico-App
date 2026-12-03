import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

class RenewMembershipUseCase {
  const RenewMembershipUseCase(this._repository);

  final PlatformRepository _repository;

  Future<Result<Restaurant>> call(int id, int months) =>
      _repository.renew(id, months);
}
