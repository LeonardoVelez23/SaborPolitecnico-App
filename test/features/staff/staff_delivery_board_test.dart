import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';
import 'package:sabor_politecnico/features/staff/data/models/staff_models.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/change_order_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/charge_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_staff_orders_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_queue_views.dart';

import '../../helpers/staff_fixtures.dart';

StaffOrder _deliveryOrder({
  int id = 10,
  StaffOrderStatus estado = StaffOrderStatus.listo,
  int? repartidorId,
  String? repartidorNombre,
  bool codigoBloqueado = false,
  StaffPayment? payment,
}) => StaffOrder(
  id: id,
  createdAt: staffBase,
  estado: estado,
  enLinea: false,
  modalidad: StaffOrderModality.domicilio,
  total: 12.5,
  lines: const [StaffOrderLine(nombre: 'Arroz marinero', cantidad: 1)],
  clienteNombre: 'Ana Mera',
  repartidorId: repartidorId,
  repartidorNombre: repartidorNombre,
  codigoBloqueado: codigoBloqueado,
  payment: payment,
);

const _approvedPayment = StaffPayment(
  id: 90,
  orderId: 10,
  estado: StaffPaymentStatus.aprobado,
  metodo: StaffPaymentMethod.tarjeta,
);

void main() {
  group('rol repartidor', () {
    test('StaffRole y UserRole reconocen repartidor y sus permisos', () {
      expect(UserRole.fromApi('repartidor'), UserRole.repartidor);
      expect(StaffRole.fromApi('repartidor'), StaffRole.repartidor);
      expect(StaffRole.fromApi(' Repartidor '), StaffRole.repartidor);
      expect(
        StaffRole.of('empleado', cargo: 'repartidor'),
        StaffRole.repartidor,
      );
      expect(StaffRole.of('cliente', cargo: 'repartidor'), isNull);

      const role = StaffRole.repartidor;
      expect(role.tabs, const [StaffTab.entregas, StaffTab.perfil]);
      expect(role.home, StaffTab.entregas);
      expect(StaffTab.values.last, StaffTab.entregas);
      expect(role.isCashier, isFalse);
      expect(role.isRestaurantAdmin, isFalse);
      expect(role.usesOrders, isFalse);
      expect(role.managesFromWeb, isFalse);
      expect(role.scope, StaffScope.branch);
      expect(role.canManageAvailability, isFalse);
      expect(role.hearsNewOrders, isFalse);
      expect(role.receivesDelayAlerts, isFalse);
      expect(role.canDeliverWithoutCode, isFalse);
      expect(role.canTakeOrders, isFalse);
    });
  });

  group('modelo StaffOrderModel con domicilio, en camino y desconocidos', () {
    Map<String, dynamic> raw({
      String modalidad = 'domicilio',
      String estado = 'en camino',
      Object? repartidor,
      int? repartidorId,
    }) => {
      'id': 21,
      'fecha': '2026-12-29',
      'hora': '12:00:00',
      'modalidad': modalidad,
      'estado': estado,
      'valor_total': '14.50',
      'costo_envio': '2.00',
      'distancia_km': '3.25',
      'repartidor_id': ?repartidorId,
      'repartidor': ?repartidor,
      'en_camino_en': '2026-12-29T17:20:00.000Z',
      'codigo_bloqueado': true,
      'detalles': const [],
    };

    test('lee domicilio, en camino, repartidor y metadatos de envío', () {
      final order = StaffOrderModel.fromJson(
        raw(
          repartidorId: 8,
          repartidor: {'nombres': 'Carlos', 'apellidos': 'Ruiz'},
        ),
      );
      expect(order.modalidad, StaffOrderModality.domicilio);
      expect(order.isDelivery, isTrue);
      expect(order.enLinea, isFalse);
      expect(order.estado, StaffOrderStatus.enCamino);
      expect(order.repartidorId, 8);
      expect(order.repartidorNombre, 'Carlos Ruiz');
      expect(order.costoEnvio, 2.0);
      expect(order.distanciaKm, 3.25);
      expect(order.enCaminoEn, DateTime.utc(2026, 12, 29, 17, 20).toLocal());
      expect(order.codigoBloqueado, isTrue);
      expect(order.needsPickupCode, isTrue);
    });

    test('un estado o modalidad desconocidos no rompen la lista', () {
      final list = StaffOrderModel.listFromJson([
        raw(modalidad: 'dron', estado: 'verificando'),
        raw(modalidad: 'domicilio', estado: 'listo'),
      ]);
      expect(list, hasLength(2));
      expect(list.first.estado, StaffOrderStatus.desconocido);
      expect(list.first.estadoRaw, 'verificando');
      expect(list.first.modalidad, StaffOrderModality.desconocida);
      expect(list.first.modalidadRaw, 'dron');
      expect(list.last.modalidad, StaffOrderModality.domicilio);
    });
  });

  group('reglas de tablero para domicilio y en camino', () {
    test('un pedido a domicilio listo no aparece en Listos del mesero', () {
      final orders = [
        _deliveryOrder(id: 1, estado: StaffOrderStatus.listo),
        staffOrder(id: 2, estado: StaffOrderStatus.listo, enLinea: true),
        staffOrder(id: 3, estado: StaffOrderStatus.listo, mesa: mesa4),
      ];
      expect(StaffRules.readyQueue(orders).map((o) => o.id), [2, 3]);
    });

    test('en camino aparece en el tablero de caja', () {
      final enCamino = _deliveryOrder(
        id: 10,
        estado: StaffOrderStatus.enCamino,
      );
      expect(StaffRules.cashierBoard([enCamino]).map((o) => o.id), [10]);
    });

    test('un pedido a domicilio listo no ofrece Entregar a ningún rol', () {
      final ready = _deliveryOrder(estado: StaffOrderStatus.listo);
      for (final role in StaffRole.values) {
        expect(StaffRules.nextStatuses(ready, role), isEmpty, reason: '$role');
      }
    });

    test(
      'en camino solo lo entrega sin código el admin cuando está bloqueado y pagado',
      () {
        final ok = _deliveryOrder(
          estado: StaffOrderStatus.enCamino,
          codigoBloqueado: true,
          payment: _approvedPayment,
        );
        final unpaid = _deliveryOrder(
          estado: StaffOrderStatus.enCamino,
          codigoBloqueado: true,
        );
        final notBlocked = _deliveryOrder(
          estado: StaffOrderStatus.enCamino,
          codigoBloqueado: false,
          payment: _approvedPayment,
        );
        final stillReady = _deliveryOrder(
          estado: StaffOrderStatus.listo,
          codigoBloqueado: true,
          payment: _approvedPayment,
        );

        expect(StaffRules.nextStatuses(ok, StaffRole.admin), [
          StaffOrderStatus.entregado,
        ]);
        expect(StaffRules.nextStatuses(unpaid, StaffRole.admin), isEmpty);
        expect(StaffRules.nextStatuses(notBlocked, StaffRole.admin), isEmpty);
        expect(StaffRules.nextStatuses(stillReady, StaffRole.admin), isEmpty);

        for (final role in StaffRole.values.where(
          (r) => r != StaffRole.admin,
        )) {
          expect(StaffRules.nextStatuses(ok, role), isEmpty, reason: '$role');
        }
      },
    );

    test('en camino solo lo cancela un administrador', () {
      final enCamino = _deliveryOrder(estado: StaffOrderStatus.enCamino);
      expect(StaffRules.canCancel(enCamino, StaffRole.admin), isTrue);
      expect(
        StaffRules.canCancel(enCamino, StaffRole.adminRestaurante),
        isTrue,
      );
      for (final role in [
        StaffRole.cajero,
        StaffRole.empleado,
        StaffRole.mesero,
        StaffRole.cocinero,
        StaffRole.repartidor,
        StaffRole.superadmin,
      ]) {
        expect(StaffRules.canCancel(enCamino, role), isFalse, reason: '$role');
      }
    });

    test('caja no cobra un pedido a domicilio en camino ni entregado', () {
      expect(
        StaffRules.canCharge(
          _deliveryOrder(estado: StaffOrderStatus.confirmado),
          StaffRole.cajero,
        ),
        isTrue,
      );
      expect(
        StaffRules.canCharge(
          _deliveryOrder(estado: StaffOrderStatus.listo),
          StaffRole.cajero,
        ),
        isTrue,
      );
      expect(
        StaffRules.canCharge(
          _deliveryOrder(estado: StaffOrderStatus.enCamino),
          StaffRole.cajero,
        ),
        isFalse,
      );
      expect(
        StaffRules.canCharge(
          _deliveryOrder(estado: StaffOrderStatus.entregado),
          StaffRole.cajero,
        ),
        isFalse,
      );
      expect(
        StaffRules.canCharge(
          _deliveryOrder(estado: StaffOrderStatus.enCamino),
          StaffRole.admin,
        ),
        isFalse,
      );
    });

    test(
      'ChangeOrderStatusUseCase exige entrega sin código para domicilio',
      () async {
        final repository = FakeStaffRepository();
        final useCase = ChangeOrderStatusUseCase(repository);
        final blockedPaid = _deliveryOrder(
          estado: StaffOrderStatus.enCamino,
          codigoBloqueado: true,
          payment: _approvedPayment,
        );

        final withCode = await useCase(
          blockedPaid,
          StaffOrderStatus.entregado,
          actorOf(StaffRole.admin),
          pickupCode: '4821',
          withoutCode: false,
        );
        expect(
          (withCode as Failed).failure,
          ForbiddenFailure(MessageCode.orderChangeNotAllowed),
        );
        expect(repository.updates, isEmpty);

        final bypass = await useCase(
          blockedPaid,
          StaffOrderStatus.entregado,
          actorOf(StaffRole.admin),
          withoutCode: true,
        );
        expect(bypass, isA<Success<void>>());
        expect(repository.updates.single.$2.entregaSinCodigo, isTrue);
        expect(repository.updates.single.$2.codigoRetiro, isNull);
      },
    );
  });

  group('vistas del tablero con pedidos a domicilio', () {
    Future<FakeStaffRepository> pumpBoard(
      WidgetTester tester, {
      required StaffRole role,
      required List<StaffOrder> orders,
      List<StaffPayment> payments = const [],
      Widget view = const StaffBoardView(),
    }) async {
      final repository = FakeStaffRepository()
        ..orders = Success(orders)
        ..payments = Success(payments);
      final vm = StaffOrdersViewModel(
        GetStaffOrdersUseCase(repository),
        ChangeOrderStatusUseCase(repository),
        ChargeOrderUseCase(repository),
        actorOf(role),
        refreshInterval: Duration.zero,
        now: () => staffBase,
      );
      addTearDown(vm.close);
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 2400);
      addTearDown(tester.view.reset);
      await vm.load();
      await tester.pumpWidget(
        BlocProvider<StaffOrdersViewModel>.value(
          value: vm,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: view,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('cocina ve la modalidad Domicilio', (tester) async {
      await pumpBoard(
        tester,
        role: StaffRole.cocinero,
        orders: [
          _deliveryOrder(id: 14, estado: StaffOrderStatus.enPreparacion),
        ],
        view: const KitchenView(),
      );
      expect(find.text('Pedido #14 · Domicilio'), findsOneWidget);
      expect(find.byKey(const Key('advance_14_listo')), findsOneWidget);
    });

    testWidgets(
      'domicilio listo muestra Esperando repartidor o su nombre, sin Entregar',
      (tester) async {
        await pumpBoard(
          tester,
          role: StaffRole.cajero,
          orders: [
            _deliveryOrder(id: 15, estado: StaffOrderStatus.listo),
            _deliveryOrder(
              id: 16,
              estado: StaffOrderStatus.listo,
              repartidorId: 8,
              repartidorNombre: 'Carlos Ruiz',
            ),
          ],
        );
        expect(find.text('Esperando repartidor'), findsOneWidget);
        expect(find.text('Repartidor: Carlos Ruiz'), findsOneWidget);
        expect(find.byKey(const Key('advance_15_entregado')), findsNothing);
        expect(find.byKey(const Key('advance_16_entregado')), findsNothing);
      },
    );

    testWidgets('mesero en Listos no ve pedidos a domicilio listos', (
      tester,
    ) async {
      await pumpBoard(
        tester,
        role: StaffRole.mesero,
        orders: [
          _deliveryOrder(id: 15, estado: StaffOrderStatus.listo),
          staffOrder(id: 17, estado: StaffOrderStatus.listo, mesa: mesa4),
        ],
        view: const ReadyView(),
      );
      expect(find.byKey(const Key('staff_order_15')), findsNothing);
      expect(find.byKey(const Key('staff_order_17')), findsOneWidget);
    });

    testWidgets('en camino: cajero no cancela, no cobra ni entrega', (
      tester,
    ) async {
      final blockedPaid = _deliveryOrder(
        id: 10,
        estado: StaffOrderStatus.enCamino,
        repartidorId: 8,
        repartidorNombre: 'Carlos Ruiz',
        codigoBloqueado: true,
      );

      await pumpBoard(
        tester,
        role: StaffRole.cajero,
        orders: [blockedPaid],
        payments: const [_approvedPayment],
      );
      expect(find.text('En camino'), findsOneWidget);
      expect(find.byKey(const Key('charge_10')), findsNothing);
      expect(find.byKey(const Key('cancel_10')), findsNothing);
      expect(find.byKey(const Key('advance_10_entregado')), findsNothing);
    });

    testWidgets(
      'en camino: admin cancela y cierra sin código solo si bloqueado y pagado',
      (tester) async {
        final blockedPaid = _deliveryOrder(
          id: 10,
          estado: StaffOrderStatus.enCamino,
          repartidorId: 8,
          repartidorNombre: 'Carlos Ruiz',
          codigoBloqueado: true,
        );

        final repo = await pumpBoard(
          tester,
          role: StaffRole.admin,
          orders: [blockedPaid],
          payments: const [_approvedPayment],
        );
        expect(find.byKey(const Key('charge_10')), findsNothing);
        expect(find.byKey(const Key('cancel_10')), findsOneWidget);
        expect(find.byKey(const Key('advance_10_entregado')), findsOneWidget);

        await tester.tap(find.byKey(const Key('advance_10_entregado')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('pickup_code_skip')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('pickup_code_skip_accept')));
        await tester.pumpAndSettle();
        expect(repo.updates.single.$2.entregaSinCodigo, isTrue);
      },
    );

    testWidgets('estado y modalidad desconocidos se muestran sin romper', (
      tester,
    ) async {
      final unknown = StaffOrderModel.fromJson({
        'id': 99,
        'fecha': '2026-12-29',
        'hora': '12:00:00',
        'modalidad': 'dron',
        'estado': 'verificando',
        'valor_total': '5.00',
        'detalles': const [],
      });
      await pumpBoard(tester, role: StaffRole.cajero, orders: [unknown]);
      expect(find.byKey(const Key('staff_order_99')), findsOneWidget);
      expect(find.text('Pedido #99 · dron'), findsOneWidget);
      expect(find.text('verificando'), findsOneWidget);
    });
  });
}
