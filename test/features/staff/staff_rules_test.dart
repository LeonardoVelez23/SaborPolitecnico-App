import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';

import '../../helpers/staff_fixtures.dart';

StaffPayment pago(int orderId, StaffPaymentStatus estado) => StaffPayment(
  id: 50 + orderId,
  orderId: orderId,
  estado: estado,
  metodo: StaffPaymentMethod.efectivo,
);

void main() {
  test('roles: pestañas e inicio según el rol (RF-54)', () {
    expect(StaffRole.fromApi('cliente'), isNull);
    expect(StaffRole.fromApi(null), isNull);
    expect(StaffRole.fromApi('Mesero'), StaffRole.mesero);
    expect(StaffRole.fromApi('cargo-raro'), StaffRole.empleado);
    expect(StaffRole.mesero.tabs, [
      StaffTab.mesas,
      StaffTab.listos,
      StaffTab.perfil,
    ]);
    expect(StaffRole.cocinero.home, StaffTab.cocina);
    expect(StaffRole.cajero.home, StaffTab.pedidos);
    expect(StaffRole.admin.tabs, contains(StaffTab.mesas));
  });

  test('el cargo distingue al superadmin y al admin de restaurante', () {
    expect(StaffRole.of('admin', cargo: 'superadmin'), StaffRole.superadmin);
    expect(
      StaffRole.of('admin', cargo: 'admin_restaurante'),
      StaffRole.adminRestaurante,
    );
    expect(StaffRole.of('admin', cargo: 'admin'), StaffRole.admin);
    expect(StaffRole.of('admin'), StaffRole.admin);
    expect(StaffRole.of('cajero', cargo: 'cajero'), StaffRole.cajero);
    expect(StaffRole.of('cliente', cargo: 'superadmin'), isNull);
    expect(StaffRole.superadmin.tabs, [StaffTab.restaurantes, StaffTab.perfil]);
    expect(StaffRole.superadmin.home, StaffTab.restaurantes);
    expect(StaffRole.superadmin.usesOrders, isFalse);
    expect(StaffRole.adminRestaurante.tabs, [
      StaffTab.pedidos,
      StaffTab.mesas,
      StaffTab.perfil,
    ]);
    expect(StaffRole.adminRestaurante.isCashier, isTrue);
    expect(StaffRole.superadmin.isCashier, isFalse);
    expect(StaffRole.superadmin.scope, StaffScope.platform);
    expect(StaffRole.adminRestaurante.scope, StaffScope.restaurant);
    expect(StaffRole.cajero.scope, StaffScope.branch);
    expect(StaffRole.superadmin.managesFromWeb, isTrue);
    expect(StaffRole.admin.managesFromWeb, isFalse);
    expect(StaffRole.admin.isRestaurantAdmin, isTrue);
    expect(StaffRole.adminRestaurante.isRestaurantAdmin, isTrue);
    expect(StaffRole.cajero.isRestaurantAdmin, isFalse);
    expect(StaffRole.superadmin.isRestaurantAdmin, isFalse);
  });

  test(
    'cola de cocina: por preparar, del más antiguo al más nuevo (CA-60)',
    () {
      final orders = [
        staffOrder(id: 1, estado: StaffOrderStatus.listo, minutesAgo: 30),
        staffOrder(id: 2, minutesAgo: 5),
        staffOrder(
          id: 3,
          estado: StaffOrderStatus.enPreparacion,
          minutesAgo: 20,
        ),
        staffOrder(id: 4, estado: StaffOrderStatus.entregado, minutesAgo: 40),
        staffOrder(id: 5, estado: StaffOrderStatus.confirmado, minutesAgo: 10),
        staffOrder(id: 6, estado: StaffOrderStatus.cancelado, minutesAgo: 50),
      ];
      expect(StaffRules.kitchenQueue(orders).map((o) => o.id), [3, 5, 2]);
      expect(StaffRules.readyQueue(orders).map((o) => o.id), [1]);
    },
  );

  test('tablero de caja: en curso y entregados sin cobrar', () {
    final orders = [
      staffOrder(id: 1, estado: StaffOrderStatus.entregado, minutesAgo: 9),
      staffOrder(
        id: 2,
        estado: StaffOrderStatus.entregado,
        payment: pago(2, StaffPaymentStatus.aprobado),
      ),
      staffOrder(id: 3, estado: StaffOrderStatus.cancelado),
      staffOrder(id: 4, estado: StaffOrderStatus.listo, minutesAgo: 1),
    ];
    expect(StaffRules.cashierBoard(orders).map((o) => o.id), [1, 4]);
  });

  test('pedidos de una mesa según se conozcan los pagos', () {
    final orders = [
      staffOrder(id: 1, mesa: mesa4, estado: StaffOrderStatus.entregado),
      staffOrder(id: 2, mesa: mesa4, minutesAgo: 3),
      staffOrder(id: 3, mesa: const TableRef(id: 5, nombre: 'Mesa 5')),
    ];
    expect(
      StaffRules.tableOrders(orders, 4, paymentsKnown: true).map((o) => o.id),
      [2, 1],
    );
    expect(
      StaffRules.tableOrders(orders, 4, paymentsKnown: false).map((o) => o.id),
      [2],
    );
  });

  test('acciones por rol: el mesero solo entrega (RN-40, CA-58)', () {
    final listo = staffOrder(estado: StaffOrderStatus.listo);
    final solicitado = staffOrder();
    expect(StaffRules.nextStatuses(listo, StaffRole.mesero), [
      StaffOrderStatus.entregado,
    ]);
    expect(StaffRules.nextStatuses(solicitado, StaffRole.mesero), isEmpty);
    expect(StaffRules.nextStatuses(solicitado, StaffRole.cocinero), [
      StaffOrderStatus.enPreparacion,
    ]);
    expect(StaffRules.nextStatuses(listo, StaffRole.cocinero), isEmpty);
    expect(StaffRules.nextStatuses(solicitado, StaffRole.cajero), [
      StaffOrderStatus.confirmado,
    ]);
    expect(StaffRules.canCancel(solicitado, StaffRole.mesero), isFalse);
    expect(StaffRules.canCancel(solicitado, StaffRole.cocinero), isFalse);
    expect(StaffRules.canCancel(solicitado, StaffRole.admin), isTrue);
  });

  test('responsables al avanzar (RN-02)', () {
    final cocinero = actorOf(StaffRole.cocinero, id: 5);
    final sinNadie = staffOrder();
    expect(
      StaffRules.changesFor(sinNadie, StaffOrderStatus.enPreparacion, cocinero),
      const StaffOrderUpdate(
        estado: StaffOrderStatus.enPreparacion,
        empleadoId: 5,
        preparacionId: 5,
      ),
    );
    final conResponsable = staffOrder(empleadoId: 2);
    expect(
      StaffRules.changesFor(
        conResponsable,
        StaffOrderStatus.confirmado,
        actorOf(StaffRole.cajero, id: 7),
      ),
      const StaffOrderUpdate(estado: StaffOrderStatus.confirmado),
    );
    expect(
      StaffRules.changesFor(
        staffOrder(estado: StaffOrderStatus.listo),
        StaffOrderStatus.entregado,
        actorOf(StaffRole.mesero),
      ),
      const StaffOrderUpdate(estado: StaffOrderStatus.entregado),
    );
    expect(
      StaffRules.changesFor(
        sinNadie,
        StaffOrderStatus.cancelado,
        actorOf(StaffRole.admin),
      ),
      const StaffOrderUpdate(estado: StaffOrderStatus.cancelado),
    );
  });

  test('cobro en caja (RN-10, RN-14)', () {
    expect(StaffRules.canCharge(staffOrder(), StaffRole.cajero), isFalse);
    final confirmado = staffOrder(estado: StaffOrderStatus.confirmado);
    expect(StaffRules.canCharge(confirmado, StaffRole.cajero), isTrue);
    expect(StaffRules.canCharge(confirmado, StaffRole.mesero), isFalse);
    expect(
      StaffRules.canCharge(
        staffOrder(
          estado: StaffOrderStatus.entregado,
          payment: pago(1, StaffPaymentStatus.aprobado),
        ),
        StaffRole.cajero,
      ),
      isFalse,
    );
    expect(
      StaffRules.canCharge(
        staffOrder(
          estado: StaffOrderStatus.listo,
          payment: pago(1, StaffPaymentStatus.pendiente),
        ),
        StaffRole.cajero,
      ),
      isTrue,
    );
    expect(StaffRules.referenceRequired(StaffPaymentMethod.efectivo), isFalse);
    expect(StaffRules.referenceRequired(StaffPaymentMethod.tarjeta), isTrue);
  });

  test('minutos de espera', () {
    final order = staffOrder(minutesAgo: 25);
    expect(StaffRules.elapsedMinutes(order, staffBase), 25);
    expect(
      StaffRules.elapsedMinutes(
        order,
        staffBase.subtract(const Duration(hours: 1)),
      ),
      0,
    );
  });
}
