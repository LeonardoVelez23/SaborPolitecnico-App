import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/staff/data/models/staff_models.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';

abstract interface class StaffRemoteDataSource {
  Future<List<StaffOrder>> getOrders();

  Future<List<StaffPayment>> getPayments();

  Future<void> updateOrder(int orderId, StaffOrderUpdate update);

  Future<void> registerPayment({
    required StaffOrder order,
    required StaffPaymentMethod method,
    required String? reference,
    required DateTime at,
  });

  Future<void> approvePayment({
    required StaffPayment payment,
    required StaffPaymentMethod method,
    required String? reference,
  });

  Future<List<DiningTable>> getTables(int sucursalId);

  Future<void> placeTableOrder({
    required int tableId,
    required Map<int, int> items,
  });
}

class StaffRemoteDataSourceImpl implements StaffRemoteDataSource {
  const StaffRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<StaffOrder>> getOrders() async =>
      StaffOrderModel.listFromJson(await _client.get('pedidos'));

  @override
  Future<List<StaffPayment>> getPayments() async =>
      StaffPaymentModel.listFromJson(await _client.get('pagos'));

  @override
  Future<void> updateOrder(int orderId, StaffOrderUpdate update) => _client.put(
    'pedidos/$orderId',
    data: {
      'estado': update.estado.apiValue,
      'empleado_id': ?update.empleadoId,
      'empleado_preparacion_id': ?update.preparacionId,
      'codigo_retiro': ?update.codigoRetiro,
      if (update.entregaSinCodigo) 'entrega_sin_codigo': true,
    },
  );

  @override
  Future<void> registerPayment({
    required StaffOrder order,
    required StaffPaymentMethod method,
    required String? reference,
    required DateTime at,
  }) => _client.post(
    'pagos',
    data: {
      'pedido_id': order.id,
      'fecha': at.toUtc().toIso8601String(),
      'valor': order.total,
      'metodo_pago': method.name,
      'numero_referencia': ?reference,
      'estado': 'aprobado',
    },
  );

  @override
  Future<void> approvePayment({
    required StaffPayment payment,
    required StaffPaymentMethod method,
    required String? reference,
  }) => _client.put(
    'pagos/${payment.id}',
    data: {
      'metodo_pago': method.name,
      'numero_referencia': ?reference,
      'estado': 'aprobado',
    },
  );

  @override
  Future<List<DiningTable>> getTables(int sucursalId) async =>
      DiningTableModel.listFromJson(
        await _client.get(
          'mesas',
          queryParameters: {'sucursal_id': sucursalId},
        ),
      );

  @override
  Future<void> placeTableOrder({
    required int tableId,
    required Map<int, int> items,
  }) => _client.post(
    'pedidos',
    data: {
      'modalidad': 'presencial',
      'mesa_id': tableId,
      'detalles': [
        for (final e in items.entries)
          {'producto_id': e.key, 'cantidad': e.value},
      ],
    },
  );
}
