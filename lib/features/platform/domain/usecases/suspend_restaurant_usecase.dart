import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

/// Motivo opcional de hasta [maxReasonLength] caracteres.
class SuspendRestaurantUseCase {
  const SuspendRestaurantUseCase(this._repository);

  static const maxReasonLength = 500;

  final PlatformRepository _repository;

  Future<Result<Restaurant>> call(int id, {String? reason}) {
    final text = reason?.trim();
    final clipped = text == null || text.isEmpty
        ? null
        : (text.length > maxReasonLength
              ? text.substring(0, maxReasonLength)
              : text);
    return _repository.suspend(id, reason: clipped);
  }
}
