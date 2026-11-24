import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/staff_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/staff_fixtures.dart';
import '../../helpers/stub_adapter.dart';

Map<String, dynamic> pedidoJson({Map<String, dynamic>? cliente}) => {
  'id': 12,
  'fecha': '2026-11-24',
  'hora': '12:30:00',
  'modalidad': 'presencial',
  'estado': 'en preparación',
  'valor_total': '7.50',
  'empleado_id': 3,
  'empleado_preparacion_id': null,
  'cliente':
      cliente ??
      {
        'nombres': 'Consumidor',
        'apellidos': 'Final',
        'identificacion': '9999999999999',
        'es_consumidor_final': true,
      },
  'mesa': {'id': 4, 'nombre': 'Mesa 4'},
  'detalles': [
    {
      'cantidad': 3,
      'producto': {'nombre': 'Limonada'},
    },
  ],
};

void main() {
  test('lee los pedidos del personal con mesa y consumidor final', () async {
    final adapter = StubAdapter(
      body: {
        'success': true,
        'data': [
          pedidoJson(),
          pedidoJson(cliente: {'nombres': 'Ana', 'apellidos': 'Mera'}),
        ],
      },
    );
    final orders = await StaffRemoteDataSourceImpl(
      apiClientWith(adapter),
    ).getOrders();

    final order = orders.first;
    expect(order.id, 12);
    expect(order.estado, StaffOrderStatus.enPreparacion);
    expect(order.enLinea, isFalse);
    expect(order.total, 7.5);
    expect(order.mesa, mesa4);
    expect(order.clienteNombre, isNull);
    expect(order.empleadoId, 3);
    expect(order.lines.single.nombre, 'Limonada');
    expect(orders.last.clienteNombre, 'Ana Mera');
  });

  test('lee las mesas activas', () async {
    final adapter = StubAdapter(
      body: {
        'success': true,
        'data': [
          {
            'id': 4,
            'nombre': 'Mesa 4',
            'activa': true,
            'ocupada': true,
            'pedidos_abiertos': 2,
            'total_pendiente': '12.40',
          },
          {'id': 5, 'nombre': 'Mesa 5', 'activa': false},
        ],
      },
    );
    final tables = await StaffRemoteDataSourceImpl(
      apiClientWith(adapter),
    ).getTables(1);

    expect(tables.single.totalPendiente, 12.4);
    expect(tables.single.ocupada, isTrue);
    expect(adapter.lastRequest!.queryParameters, {'sucursal_id': 1});
  });

  test('el mesero solo envía el estado al entregar', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': {}});
    await StaffRemoteDataSourceImpl(apiClientWith(adapter)).updateOrder(
      12,
      const StaffOrderUpdate(estado: StaffOrderStatus.entregado),
    );
    expect(adapter.lastRequest!.method, 'PUT');
    expect(adapter.lastRequest!.path, 'pedidos/12');
    expect(jsonDecode(jsonEncode(adapter.lastRequest!.data)), {
      'estado': 'entregado',
    });
  });

  test('la ronda de la mesa va sin cliente (consumidor final)', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': {}});
    await StaffRemoteDataSourceImpl(
      apiClientWith(adapter),
    ).placeTableOrder(tableId: 4, items: {7: 2});
    expect(adapter.lastRequest!.data, {
      'modalidad': 'presencial',
      'mesa_id': 4,
      'detalles': [
        {'producto_id': 7, 'cantidad': 2},
      ],
    });
  });

  test('el cobro en caja se registra aprobado', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': {}});
    await StaffRemoteDataSourceImpl(apiClientWith(adapter)).registerPayment(
      order: staffOrder(id: 12, total: 7.5),
      method: StaffPaymentMethod.efectivo,
      reference: null,
      at: DateTime.utc(2026, 11, 24, 17),
    );
    expect(adapter.lastRequest!.data, {
      'pedido_id': 12,
      'fecha': '2026-11-24T17:00:00.000Z',
      'valor': 7.5,
      'metodo_pago': 'efectivo',
      'estado': 'aprobado',
    });
  });
}
