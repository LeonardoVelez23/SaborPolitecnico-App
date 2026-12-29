import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';
import 'package:sabor_politecnico/features/deliveries/domain/repositories/deliveries_repository.dart';

/// Obtiene las entregas disponibles y las asignadas al repartidor.
class GetDeliveriesUseCase {
  const GetDeliveriesUseCase(this._repository);

  final DeliveriesRepository _repository;

  Future<Result<DeliveriesBoard>> call() => _repository.getDeliveries();
}
