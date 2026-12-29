import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';

/// Contrato de acceso a entregas del repartidor (`/entregas`, M14).
abstract interface class DeliveriesRepository {
  /// Lista de entregas disponibles y asignadas al repartidor (`GET /entregas`).
  Future<Result<DeliveriesBoard>> getDeliveries();

  /// Toma una entrega disponible (`POST /entregas/:id/tomar`).
  Future<Result<void>> takeDelivery(int orderId);

  /// Marca una entrega asignada como en camino (`POST /entregas/:id/en-camino`).
  Future<Result<void>> markOnTheWay(int orderId);

  /// Completa una entrega con el código de 4 dígitos y, si aplica,
  /// confirmando el cobro en efectivo (`POST /entregas/:id/entregar`).
  Future<Result<void>> completeDelivery(
    int orderId, {
    required String pickupCode,
    required bool cashCollected,
  });
}
