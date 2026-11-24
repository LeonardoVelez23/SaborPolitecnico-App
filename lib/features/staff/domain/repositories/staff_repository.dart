import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';

abstract interface class StaffRepository {
  /// Pedidos del alcance del empleado (`GET /pedidos`), sin pagos.
  Future<Result<List<StaffOrder>>> getOrders();

  /// Pagos del alcance (`GET /pagos`, solo caja).
  Future<Result<List<StaffPayment>>> getPayments();

  Future<Result<void>> updateOrder(int orderId, StaffOrderUpdate update);

  /// Registra el cobro en caja como aprobado (`POST /pagos`).
  Future<Result<void>> registerPayment({
    required StaffOrder order,
    required StaffPaymentMethod method,
    required String? reference,
    required DateTime at,
  });

  /// Aprueba un pago pendiente o rechazado (`PUT /pagos/:id`).
  Future<Result<void>> approvePayment({
    required StaffPayment payment,
    required StaffPaymentMethod method,
    required String? reference,
  });

  /// Mesas activas de la sucursal (`GET /mesas`).
  Future<Result<List<DiningTable>>> getTables(int sucursalId);

  /// Pedido presencial de una mesa (`POST /pedidos`); sin cliente queda a
  /// nombre del consumidor final (RN-38). [items]: producto → cantidad.
  Future<Result<void>> placeTableOrder({
    required int tableId,
    required Map<int, int> items,
  });
}
