import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

class SetMembershipExpiryUseCase {
  const SetMembershipExpiryUseCase(this._repository);

  final PlatformRepository _repository;

  /// `null` quita la fecha de vencimiento.
  Future<Result<Restaurant>> call(int id, DateTime? date) =>
      _repository.setExpiry(id, date);
}
