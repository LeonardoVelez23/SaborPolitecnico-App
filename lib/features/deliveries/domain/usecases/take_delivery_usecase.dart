import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/domain/repositories/deliveries_repository.dart';

/// Asigna un pedido disponible al repartidor actual (`POST /entregas/:id/tomar`).
class TakeDeliveryUseCase {
  const TakeDeliveryUseCase(this._repository);

  final DeliveriesRepository _repository;

  Future<Result<void>> call(int orderId) => _repository.takeDelivery(orderId);
}
