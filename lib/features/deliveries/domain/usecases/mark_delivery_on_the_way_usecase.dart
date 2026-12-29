import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/domain/repositories/deliveries_repository.dart';

/// Marca un pedido asignado en `listo` como `en camino`.
class MarkDeliveryOnTheWayUseCase {
  const MarkDeliveryOnTheWayUseCase(this._repository);

  final DeliveriesRepository _repository;

  Future<Result<void>> call(int orderId) => _repository.markOnTheWay(orderId);
}
