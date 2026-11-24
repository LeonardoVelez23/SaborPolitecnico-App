import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/change_order_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/charge_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_staff_orders_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_tables_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/place_table_order_usecase.dart';

import '../../helpers/staff_fixtures.dart';

DiningTable mesa(int id, String nombre) => DiningTable(
  id: id,
  nombre: nombre,
  ocupada: false,
  pedidosAbiertos: 0,
  totalPendiente: 0,
);

void main() {
  late FakeStaffRepository repository;

  setUp(() => repository = FakeStaffRepository());

  group('GetStaffOrdersUseCase', () {
    test('caja: une cada pedido con su pago', () async {
      repository
        ..orders = Success([staffOrder(id: 1), staffOrder(id: 2)])
        ..payments = const Success([
          StaffPayment(
            id: 8,
            orderId: 2,
            estado: StaffPaymentStatus.aprobado,
            metodo: StaffPaymentMethod.tarjeta,
          ),
        ]);

      final result = await GetStaffOrdersUseCase(repository)(
        withPayments: true,
      );

      final orders = (result as Success<List<StaffOrder>>).value;
      expect(orders[0].payment, isNull);
      expect(orders[1].isPaid, isTrue);
    });

    test(
      'sin pagos no los pide (mesero y cocinero no pueden leerlos)',
      () async {
        await GetStaffOrdersUseCase(repository)(withPayments: false);
        expect(repository.getPaymentsCalls, 0);
      },
    );

    test('un error en los pagos se propaga', () async {
      repository.payments = const Failed(NetworkFailure('sin red'));
      final result = await GetStaffOrdersUseCase(repository)(
        withPayments: true,
      );
      expect((result as Failed).failure, const NetworkFailure('sin red'));
    });
  });

  group('ChangeOrderStatusUseCase', () {
    test('el mesero entrega un pedido listo (CA-58)', () async {
      final result = await ChangeOrderStatusUseCase(repository)(
        staffOrder(id: 3, estado: StaffOrderStatus.listo),
        StaffOrderStatus.entregado,
        actorOf(StaffRole.mesero),
      );
      expect(result, isA<Success<void>>());
      expect(repository.updates.single, (
        3,
        const StaffOrderUpdate(estado: StaffOrderStatus.entregado),
      ));
    });

    test('el mesero no inicia la preparación ni cancela (CA-58)', () async {
      final usecase = ChangeOrderStatusUseCase(repository);
      for (final to in [
        StaffOrderStatus.enPreparacion,
        StaffOrderStatus.cancelado,
      ]) {
        final result = await usecase(
          staffOrder(),
          to,
          actorOf(StaffRole.mesero),
        );
        expect(
          (result as Failed).failure,
          ForbiddenFailure(MessageCode.orderChangeNotAllowed),
        );
      }
      expect(repository.updates, isEmpty);
    });
  });

  group('ChargeOrderUseCase', () {
    final listo = staffOrder(id: 4, estado: StaffOrderStatus.listo);

    test('con tarjeta exige la referencia (RN-14)', () async {
      final result = await ChargeOrderUseCase(repository)(
        listo,
        actorOf(StaffRole.cajero),
        method: StaffPaymentMethod.tarjeta,
        reference: '  ',
      );
      expect(
        (result as Failed).failure,
        ValidationFailure(MessageCode.paymentReferenceRequired),
      );
      expect(repository.registered, isEmpty);
    });

    test('sin pago previo lo registra', () async {
      await ChargeOrderUseCase(repository)(
        listo,
        actorOf(StaffRole.cajero),
        method: StaffPaymentMethod.efectivo,
        reference: '',
      );
      expect(repository.registered.single, (
        4,
        StaffPaymentMethod.efectivo,
        null,
      ));
    });

    test('con un pago pendiente lo aprueba', () async {
      final pendiente = listo.withPayment(
        const StaffPayment(
          id: 30,
          orderId: 4,
          estado: StaffPaymentStatus.pendiente,
          metodo: StaffPaymentMethod.tarjeta,
        ),
      );
      await ChargeOrderUseCase(repository)(
        pendiente,
        actorOf(StaffRole.admin),
        method: StaffPaymentMethod.transferencia,
        reference: ' TR-1 ',
      );
      expect(repository.approved.single, (
        30,
        StaffPaymentMethod.transferencia,
        'TR-1',
      ));
    });

    test('el mesero no cobra', () async {
      final result = await ChargeOrderUseCase(repository)(
        listo,
        actorOf(StaffRole.mesero),
        method: StaffPaymentMethod.efectivo,
      );
      expect(result, isA<Failed<void>>());
    });
  });

  test('PlaceTableOrderUseCase no envía una ronda vacía', () async {
    final usecase = PlaceTableOrderUseCase(repository);
    final empty = await usecase(tableId: 4, items: {7: 0});
    expect((empty as Failed).failure, ValidationFailure(MessageCode.cartEmpty));
    await usecase(tableId: 4, items: {7: 2, 8: 0});
    expect(repository.placed.single.$1, 4);
    expect(repository.placed.single.$2, {7: 2});
  });

  test('GetTablesUseCase ordena las mesas de forma natural', () async {
    repository.tables = Success([
      mesa(1, 'Mesa 10'),
      mesa(2, 'Mesa 2'),
      mesa(3, 'Barra'),
      mesa(4, 'Mesa 1'),
    ]);
    final result = await GetTablesUseCase(repository)(1);
    expect((result as Success<List<DiningTable>>).value.map((t) => t.nombre), [
      'Barra',
      'Mesa 1',
      'Mesa 2',
      'Mesa 10',
    ]);
  });
}
