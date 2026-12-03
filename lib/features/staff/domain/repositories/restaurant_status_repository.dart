import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/restaurant_status.dart';

abstract interface class RestaurantStatusRepository {
  /// Estado del restaurante del empleado; `Success(null)` si no aplica
  /// (cliente o personal sin restaurante).
  Future<Result<RestaurantStatus?>> getStatus();
}
