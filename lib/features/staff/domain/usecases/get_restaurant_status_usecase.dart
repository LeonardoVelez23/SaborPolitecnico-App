import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/restaurant_status.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/restaurant_status_repository.dart';

/// Consulta si la plataforma suspendió el restaurante del empleado.
class GetRestaurantStatusUseCase {
  const GetRestaurantStatusUseCase(this._repository);

  final RestaurantStatusRepository _repository;

  Future<Result<RestaurantStatus?>> call() => _repository.getStatus();
}
