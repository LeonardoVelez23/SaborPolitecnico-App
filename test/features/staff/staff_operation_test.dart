import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/branch_pause_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/staff_catalog_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/staff_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/data/models/branch_pause_model.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/store_new_order_sound_preferences.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/new_order_detector.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_catalog_rules.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/branch_pause_usecases.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/change_order_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/charge_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_staff_orders_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/new_order_alerts.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/staff_catalog_usecases.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/new_order_sound_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_viewmodel.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/staff_fixtures.dart';
import '../../helpers/staff_operation_fakes.dart';
import '../../helpers/stub_adapter.dart';

const _seco = StaffProduct(
  id: 1,
  nombre: 'Seco de pollo',
  disponible: true,
  categoria: 'Almuerzos',
  precio: 3.5,
);
const _limonada = StaffProduct(
  id: 2,
  nombre: 'Limonada',
  disponible: false,
  categoria: 'Bebidas',
  precio: 1,
);
const _ceviche = StaffProduct(
  id: 3,
  nombre: 'Cebiche Mixto',
  disponible: true,
  categoria: 'Mariscos',
  precio: 6,
);

void main() {
  group('código de retiro (RF-98)', () {
    final online = staffOrder(
      id: 5,
      estado: StaffOrderStatus.listo,
      enLinea: true,
    );
    final inPerson = staffOrder(id: 6, estado: StaffOrderStatus.listo);

    test('solo entregar un pedido en línea lo exige', () {
      expect(
        StaffRules.requiresPickupCode(online, StaffOrderStatus.entregado),
        isTrue,
      );
      expect(
        StaffRules.requiresPickupCode(inPerson, StaffOrderStatus.entregado),
        isFalse,
      );
      expect(
        StaffRules.requiresPickupCode(online, StaffOrderStatus.cancelado),
        isFalse,
      );
    });

    test('un código válido tiene exactamente 4 dígitos', () {
      for (final ok in ['4821', '0000', '0042']) {
        expect(StaffRules.isPickupCode(ok), isTrue, reason: ok);
      }
      for (final bad in ['', '123', '12345', 'abcd', '12 4', null]) {
        expect(StaffRules.isPickupCode(bad), isFalse, reason: '$bad');
      }
    });

    test('los cambios llevan el código solo al entregar en línea', () {
      final cashier = actorOf(StaffRole.cajero);
      expect(
        StaffRules.changesFor(
          online,
          StaffOrderStatus.entregado,
          cashier,
          pickupCode: '4821',
        ).codigoRetiro,
        '4821',
      );
      expect(
        StaffRules.changesFor(
          inPerson,
          StaffOrderStatus.entregado,
          cashier,
          pickupCode: '4821',
        ).codigoRetiro,
        isNull,
      );
      expect(
        StaffRules.changesFor(
          staffOrder(estado: StaffOrderStatus.confirmado, enLinea: true),
          StaffOrderStatus.enPreparacion,
          cashier,
          pickupCode: '4821',
        ).codigoRetiro,
        isNull,
      );
    });

    test('el caso de uso no entrega sin un código bien formado', () async {
      final repository = FakeStaffRepository();
      final useCase = ChangeOrderStatusUseCase(repository);
      final cashier = actorOf(StaffRole.cajero);

      for (final code in [null, '12']) {
        final result = await useCase(
          online,
          StaffOrderStatus.entregado,
          cashier,
          pickupCode: code,
        );
        expect((result as Failed).failure.code, MessageCode.pickupCodeRequired);
      }
      expect(repository.updates, isEmpty);

      final ok = await useCase(
        online,
        StaffOrderStatus.entregado,
        cashier,
        pickupCode: '4821',
      );
      expect(ok, isA<Success<void>>());
      expect(repository.updates.single.$2.codigoRetiro, '4821');
    });

    test('un pedido presencial se entrega sin código', () async {
      final repository = FakeStaffRepository();
      final result = await ChangeOrderStatusUseCase(repository)(
        inPerson,
        StaffOrderStatus.entregado,
        actorOf(StaffRole.cajero),
      );
      expect(result, isA<Success<void>>());
      expect(repository.updates.single.$2.codigoRetiro, isNull);
    });

    test('se envía codigo_retiro en el PUT', () async {
      final adapter = StubAdapter(body: {'success': true, 'data': {}});
      await StaffRemoteDataSourceImpl(apiClientWith(adapter)).updateOrder(
        5,
        const StaffOrderUpdate(
          estado: StaffOrderStatus.entregado,
          codigoRetiro: '4821',
        ),
      );
      expect(jsonDecode(jsonEncode(adapter.lastRequest!.data)), {
        'estado': 'entregado',
        'codigo_retiro': '4821',
      });
    });

    test('el viewmodel entrega con el código y guarda el rechazo', () async {
      final repository = FakeStaffRepository()..orders = Success([online]);
      final vm = StaffOrdersViewModel(
        GetStaffOrdersUseCase(repository),
        ChangeOrderStatusUseCase(repository),
        ChargeOrderUseCase(repository),
        actorOf(StaffRole.cajero),
        refreshInterval: Duration.zero,
        now: () => staffBase,
      );
      addTearDown(vm.close);
      await vm.load();

      repository.action = const Failed(
        ServerFailure('El código de retiro no coincide', statusCode: 400),
      );
      expect(
        await vm.changeStatus(
          online,
          StaffOrderStatus.entregado,
          pickupCode: '0000',
        ),
        isFalse,
      );
      expect(
        vm.state.actionFailure?.message,
        'El código de retiro no coincide',
      );

      repository.action = const Success(null);
      expect(
        await vm.changeStatus(
          online,
          StaffOrderStatus.entregado,
          pickupCode: '4821',
        ),
        isTrue,
      );
      expect(repository.updates.last.$2.codigoRetiro, '4821');
    });
  });

  group('permisos por rol (RF-99 a RF-101)', () {
    test(
      'cocinero, cajero, empleado y admin de sucursal ven Productos; el mesero no',
      () {
        for (final role in [
          StaffRole.cocinero,
          StaffRole.cajero,
          StaffRole.empleado,
          StaffRole.admin,
        ]) {
          expect(role.tabs, contains(StaffTab.productos), reason: '$role');
          expect(role.canManageAvailability, isTrue);
          expect(role.hearsNewOrders, isTrue);
        }
        for (final role in [
          StaffRole.mesero,
          StaffRole.adminRestaurante,
          StaffRole.superadmin,
        ]) {
          expect(
            role.tabs,
            isNot(contains(StaffTab.productos)),
            reason: '$role',
          );
          expect(role.canManageAvailability, isFalse);
          expect(role.hearsNewOrders, isFalse);
        }
      },
    );

    test('Productos va antes de Perfil y no cambia el inicio', () {
      expect(StaffRole.cocinero.tabs, [
        StaffTab.cocina,
        StaffTab.productos,
        StaffTab.perfil,
      ]);
      expect(StaffRole.cajero.tabs.last, StaffTab.perfil);
      expect(StaffRole.cocinero.home, StaffTab.cocina);
      expect(StaffRole.admin.home, StaffTab.pedidos);
    });
  });

  group('lista de productos', () {
    test('los agotados van arriba y luego por nombre sin tildes', () {
      expect(StaffCatalogRules.sorted([_seco, _ceviche, _limonada]), [
        _limonada,
        _ceviche,
        _seco,
      ]);
    });

    test('el buscador ignora mayúsculas y tildes y mira la categoría', () {
      final all = [_seco, _limonada, _ceviche];
      expect(StaffCatalogRules.filtered(all, 'CEBICHE'), [_ceviche]);
      expect(StaffCatalogRules.filtered(all, 'cebiche'), [_ceviche]);
      expect(StaffCatalogRules.filtered(all, 'bebida'), [_limonada]);
      expect(StaffCatalogRules.filtered(all, 'almuerzo'), [_seco]);
      expect(StaffCatalogRules.filtered(all, '  '), all);
      expect(StaffCatalogRules.filtered(all, 'pizza'), isEmpty);
    });
  });

  group('StaffProductsViewModel', () {
    late FakeCatalogSource source;
    late FakeCatalogRepository repository;

    setUp(() {
      source = FakeCatalogSource()
        ..result = const Success([_seco, _ceviche, _limonada]);
      repository = FakeCatalogRepository();
    });

    StaffProductsViewModel build() => StaffProductsViewModel(
      GetStaffProductsUseCase(source),
      SetProductAvailabilityUseCase(repository),
      sucursalId: 1,
    );

    test('carga con los agotados arriba', () async {
      final vm = build();
      addTearDown(vm.close);
      await vm.load();

      expect(vm.state.status, StaffProductsStatus.ready);
      expect(vm.state.products.first, _limonada);
    });

    test(
      'un error en la primera carga se muestra; en una recarga no',
      () async {
        source.result = const Failed(NetworkFailure('sin red'));
        final vm = build();
        addTearDown(vm.close);
        await vm.load();
        expect(vm.state.status, StaffProductsStatus.failure);

        source.result = const Success([_seco]);
        await vm.load();
        source.result = const Failed(NetworkFailure('sin red'));
        await vm.load();
        expect(vm.state.status, StaffProductsStatus.ready);
        expect(vm.state.products, [_seco]);
      },
    );

    test('agotar un producto se ve al instante y queda guardado', () async {
      final vm = build();
      addTearDown(vm.close);
      await vm.load();

      final future = vm.setAvailable(_seco, available: false);
      // Optimista: ya cambió y el interruptor está ocupado.
      expect(
        vm.state.products.firstWhere((p) => p.id == 1).disponible,
        isFalse,
      );
      expect(vm.state.busyIds, {1});
      expect(await future, isTrue);

      expect(repository.changes, [(1, false)]);
      expect(vm.state.busyIds, isEmpty);
      expect(vm.state.actionFailure, isNull);
      expect(
        vm.state.products.firstWhere((p) => p.id == 1).disponible,
        isFalse,
      );
    });

    test('si el servidor lo rechaza, el interruptor vuelve atrás', () async {
      repository.result = const Failed(ServerFailure('Sin permiso'));
      final vm = build();
      addTearDown(vm.close);
      await vm.load();

      expect(await vm.setAvailable(_seco, available: false), isFalse);

      expect(vm.state.products.firstWhere((p) => p.id == 1).disponible, isTrue);
      expect(vm.state.actionFailure, const ServerFailure('Sin permiso'));
      vm.clearActionFailure();
      expect(vm.state.actionFailure, isNull);
    });

    test('reactivar un agotado también revierte si falla', () async {
      repository.result = const Failed(NetworkFailure('sin red'));
      final vm = build();
      addTearDown(vm.close);
      await vm.load();

      await vm.setAvailable(_limonada, available: true);

      expect(
        vm.state.products.firstWhere((p) => p.id == 2).disponible,
        isFalse,
      );
    });

    test('buscar filtra sin tocar la lista cargada', () async {
      final vm = build();
      addTearDown(vm.close);
      await vm.load();

      vm.search('cebiche');
      expect(vm.state.visible, [_ceviche]);
      expect(vm.state.products, hasLength(3));
    });

    test(
      'PATCH productos/:id/estado envía disponible o no disponible',
      () async {
        final adapter = StubAdapter(body: {'success': true, 'data': {}});
        final remote = StaffCatalogRemoteDataSourceImpl(apiClientWith(adapter));

        await remote.setAvailability(9, available: false);
        expect(adapter.lastRequest!.method, 'PATCH');
        expect(adapter.lastRequest!.path, 'productos/9/estado');
        expect(adapter.lastRequest!.data, {'estado': 'no disponible'});

        await remote.setAvailability(9, available: true);
        expect(adapter.lastRequest!.data, {'estado': 'disponible'});
      },
    );
  });

  group('pausa de pedidos (RF-100)', () {
    final now = DateTime(2026, 12, 8, 13);

    test('la pausa solo cuenta antes de su fin', () {
      final pause = BranchPause(until: DateTime(2026, 12, 8, 13, 40));
      expect(pause.isActiveAt(now), isTrue);
      expect(pause.isActiveAt(DateTime(2026, 12, 8, 13, 40)), isFalse);
      expect(pause.isActiveAt(DateTime(2026, 12, 8, 14)), isFalse);
      expect(BranchPause.none.isActiveAt(now), isFalse);
    });

    test('solo se ofrecen 10, 20, 30 y 60 minutos', () {
      expect(BranchPause.minuteOptions, [10, 20, 30, 60]);
      expect(BranchPause.isValidMinutes(30), isTrue);
      expect(BranchPause.isValidMinutes(15), isFalse);
    });

    test('lee pausada_hasta y motivo_pausa; sin fecha es sin pausa', () {
      final pause = BranchPauseModel.fromJson({
        'id': 1,
        'pausada_hasta': '2026-12-08T18:40:00.000Z',
        'motivo_pausa': ' Falta de gas ',
      });
      expect(pause.until, DateTime.utc(2026, 12, 8, 18, 40).toLocal());
      expect(pause.reason, 'Falta de gas');

      expect(
        BranchPauseModel.fromJson({'pausada_hasta': null}),
        BranchPause.none,
      );
      expect(
        BranchPauseModel.fromJson({'pausada_hasta': 'x'}),
        BranchPause.none,
      );
      expect(BranchPauseModel.fromJson('nada'), BranchPause.none);
      expect(
        BranchPauseModel.fromJson({
          'pausada_hasta': '2026-12-08T18:40:00Z',
          'motivo_pausa': '  ',
        }).reason,
        isNull,
      );
    });

    test('pausar valida la duración y el largo del motivo', () async {
      final repository = FakeBranchPauseRepository();
      final useCase = PauseBranchUseCase(repository);

      final badMinutes = await useCase(1, 15);
      expect((badMinutes as Failed).failure.code, MessageCode.fieldTooLong);
      final badReason = await useCase(1, 10, reason: 'x' * 81);
      expect(badReason, isA<Failed<void>>());
      expect(repository.paused, isEmpty);

      await useCase(1, 20, reason: '  Falta de gas ');
      await useCase(1, 30, reason: '   ');
      expect(repository.paused, [(20, 'Falta de gas'), (30, null)]);
    });

    test('PUT y DELETE de sucursales/:id/pausa', () async {
      final adapter = StubAdapter(body: {'success': true, 'data': {}});
      final remote = BranchPauseRemoteDataSourceImpl(apiClientWith(adapter));

      await remote.pause(4, 30, reason: 'Falta de gas');
      expect(adapter.lastRequest!.method, 'PUT');
      expect(adapter.lastRequest!.path, 'sucursales/4/pausa');
      expect(adapter.lastRequest!.data, {
        'minutos': 30,
        'motivo': 'Falta de gas',
      });
      await remote.pause(4, 10);
      expect(adapter.lastRequest!.data, {'minutos': 10});

      await remote.resume(4);
      expect(adapter.lastRequest!.method, 'DELETE');
      expect(adapter.lastRequest!.path, 'sucursales/4/pausa');
    });

    test('lee la pausa de GET sucursales/:id', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': {
            'id': 4,
            'pausada_hasta': '2026-12-08T18:40:00Z',
            'motivo_pausa': null,
          },
        },
      );
      final pause = await BranchPauseRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).get(4);
      expect(adapter.lastRequest!.path, 'sucursales/4');
      expect(pause.until, DateTime.utc(2026, 12, 8, 18, 40).toLocal());
    });

    group('BranchPauseViewModel', () {
      late FakeBranchPauseRepository repository;

      setUp(() => repository = FakeBranchPauseRepository());

      BranchPauseViewModel build() => BranchPauseViewModel(
        GetBranchPauseUseCase(repository),
        PauseBranchUseCase(repository),
        ResumeBranchUseCase(repository),
        sucursalId: 1,
        refreshInterval: Duration.zero,
        now: () => now,
      );

      test('lee la pausa vigente y distingue la vencida', () async {
        repository.current = Success(
          BranchPause(until: DateTime(2026, 12, 8, 13, 40), reason: 'Gas'),
        );
        final vm = build();
        addTearDown(vm.close);
        await vm.load();
        expect(vm.state.isPaused, isTrue);
        expect(vm.state.pause.reason, 'Gas');

        repository.current = Success(
          BranchPause(until: DateTime(2026, 12, 8, 12, 59)),
        );
        await vm.load();
        expect(vm.state.isPaused, isFalse);
      });

      test('pausar envía los minutos y vuelve a leer', () async {
        final vm = build();
        addTearDown(vm.close);
        repository.current = Success(
          BranchPause(until: DateTime(2026, 12, 8, 13, 30)),
        );

        expect(await vm.pauseOrders(30, reason: 'Gas'), isTrue);

        expect(repository.paused, [(30, 'Gas')]);
        expect(repository.gets, 1);
        expect(vm.state.isPaused, isTrue);
        expect(vm.state.busy, isFalse);
      });

      test('reanudar quita la pausa al instante', () async {
        repository.current = Success(
          BranchPause(until: DateTime(2026, 12, 8, 13, 40)),
        );
        final vm = build();
        addTearDown(vm.close);
        await vm.load();
        // El servidor ya no la tiene; aunque la lectura fallara, se ve libre.
        repository.current = const Failed(NetworkFailure('sin red'));

        expect(await vm.resumeOrders(), isTrue);

        expect(repository.resumed, 1);
        expect(vm.state.isPaused, isFalse);
      });

      test('un rechazo queda para avisarlo y no cambia la pausa', () async {
        repository.action = const Failed(ServerFailure('Sin permiso'));
        final vm = build();
        addTearDown(vm.close);

        expect(await vm.pauseOrders(10), isFalse);

        expect(vm.state.actionFailure, const ServerFailure('Sin permiso'));
        expect(vm.state.isPaused, isFalse);
        vm.clearActionFailure();
        expect(vm.state.actionFailure, isNull);
      });

      test('una lectura fallida conserva lo último que se supo', () async {
        repository.current = Success(
          BranchPause(until: DateTime(2026, 12, 8, 13, 40)),
        );
        final vm = build();
        addTearDown(vm.close);
        await vm.load();
        repository.current = const Failed(NetworkFailure('sin red'));
        await vm.load();
        expect(vm.state.isPaused, isTrue);
      });
    });
  });

  group('pedidos nuevos (RF-101)', () {
    StaffOrder order(int id, StaffOrderStatus estado, {bool enLinea = true}) =>
        staffOrder(id: id, estado: estado, enLinea: enLinea);

    test('cocina: cola por preparar; caja: solo solicitados', () {
      final orders = [
        order(1, StaffOrderStatus.solicitado),
        order(2, StaffOrderStatus.confirmado),
        order(3, StaffOrderStatus.enPreparacion),
        order(4, StaffOrderStatus.listo),
        order(5, StaffOrderStatus.entregado),
      ];
      expect(
        StaffRules.alertQueue(orders, StaffRole.cocinero).map((o) => o.id),
        [1, 2, 3],
      );
      expect(StaffRules.alertQueue(orders, StaffRole.cajero).map((o) => o.id), [
        1,
      ]);
      expect(StaffRules.alertQueue(orders, StaffRole.admin).map((o) => o.id), [
        1,
      ]);
      expect(StaffRules.alertQueue(orders, StaffRole.mesero), isEmpty);
      expect(
        StaffRules.alertQueue(orders, StaffRole.empleado).map((o) => o.id),
        [1],
      );
    });

    test(
      'la primera carga no avisa; las siguientes avisan solo de los nuevos',
      () {
        final detector = NewOrderDetector();
        final first = [order(1, StaffOrderStatus.solicitado)];

        expect(detector.detect(first, StaffRole.cajero), isEmpty);
        // Mismos pedidos: nada nuevo.
        expect(detector.detect(first, StaffRole.cajero), isEmpty);

        final second = [...first, order(2, StaffOrderStatus.solicitado)];
        expect(detector.detect(second, StaffRole.cajero).map((o) => o.id), [2]);
        // Ya visto: no repite.
        expect(detector.detect(second, StaffRole.cajero), isEmpty);
      },
    );

    test('un pedido que ya se vio y cambia de estado no vuelve a avisar', () {
      final detector = NewOrderDetector()
        ..detect([order(1, StaffOrderStatus.solicitado)], StaffRole.cocinero);

      expect(
        detector.detect([
          order(1, StaffOrderStatus.confirmado),
        ], StaffRole.cocinero),
        isEmpty,
      );
    });

    test('un pedido nuevo fuera de la cola del rol no avisa', () {
      final detector = NewOrderDetector()..detect(const [], StaffRole.cajero);

      expect(
        detector.detect([order(7, StaffOrderStatus.listo)], StaffRole.cajero),
        isEmpty,
      );
      // Y quedó visto: tampoco avisa si luego cambia.
      expect(
        detector.detect([
          order(7, StaffOrderStatus.solicitado),
        ], StaffRole.cajero),
        isEmpty,
      );
    });

    test('el mesero nunca recibe avisos', () {
      final detector = NewOrderDetector()..detect(const [], StaffRole.mesero);
      expect(
        detector.detect([
          order(1, StaffOrderStatus.solicitado),
        ], StaffRole.mesero),
        isEmpty,
      );
    });

    group('NewOrderAlerts', () {
      late FakeNewOrderAlert alert;
      late MemoryKeyValueStore store;
      late NewOrderAlerts alerts;

      setUp(() {
        alert = FakeNewOrderAlert();
        store = MemoryKeyValueStore();
        alerts = NewOrderAlerts(alert, StoreNewOrderSoundPreferences(store));
      });

      test('avisa una vez por tanda de pedidos nuevos', () async {
        await alerts.onOrdersLoaded([
          order(1, StaffOrderStatus.solicitado),
        ], StaffRole.cajero);
        expect(alert.notified, isEmpty);

        final count = await alerts.onOrdersLoaded([
          order(1, StaffOrderStatus.solicitado),
          order(2, StaffOrderStatus.solicitado),
          order(3, StaffOrderStatus.solicitado),
        ], StaffRole.cajero);

        expect(count, 2);
        expect(alert.notified, [2]);
      });

      test('con el sonido apagado no avisa', () async {
        await StoreNewOrderSoundPreferences(store).setEnabled(enabled: false);
        await alerts.onOrdersLoaded(const [], StaffRole.cocinero);

        await alerts.onOrdersLoaded([
          order(1, StaffOrderStatus.solicitado),
        ], StaffRole.cocinero);

        expect(alert.notified, isEmpty);
      });

      test('pide el permiso solo a quien oye avisos y no lo apagó', () async {
        await alerts.prepare(StaffRole.mesero);
        expect(alert.permissionRequests, 0);

        await alerts.prepare(StaffRole.cocinero);
        expect(alert.permissionRequests, 1);

        await StoreNewOrderSoundPreferences(store).setEnabled(enabled: false);
        await alerts.prepare(StaffRole.cocinero);
        expect(alert.permissionRequests, 1);
      });
    });

    test('la recarga del viewmodel dispara el aviso de lo nuevo', () async {
      final repository = FakeStaffRepository()
        ..orders = Success([order(1, StaffOrderStatus.solicitado)]);
      final alert = FakeNewOrderAlert();
      final vm = StaffOrdersViewModel(
        GetStaffOrdersUseCase(repository),
        ChangeOrderStatusUseCase(repository),
        ChargeOrderUseCase(repository),
        actorOf(StaffRole.cocinero),
        refreshInterval: Duration.zero,
        now: () => staffBase,
        alerts: NewOrderAlerts(
          alert,
          StoreNewOrderSoundPreferences(MemoryKeyValueStore()),
        ),
      );
      addTearDown(vm.close);

      await vm.load();
      await Future<void>.delayed(Duration.zero);
      expect(alert.notified, isEmpty, reason: 'primera carga');

      repository.orders = Success([
        order(1, StaffOrderStatus.solicitado),
        order(2, StaffOrderStatus.solicitado),
      ]);
      await vm.load();
      await Future<void>.delayed(Duration.zero);

      expect(alert.notified, [1]);
    });
  });

  group('interruptor del sonido', () {
    test('está activado por defecto y se guarda en el teléfono', () async {
      final store = MemoryKeyValueStore();
      final preferences = StoreNewOrderSoundPreferences(store);
      expect(await preferences.isEnabled(), isTrue);

      final vm = NewOrderSoundViewModel(preferences);
      addTearDown(vm.close);
      await vm.load();
      expect(vm.state, const NewOrderSoundState(enabled: true, loaded: true));

      await vm.setEnabled(enabled: false);
      expect(vm.state.enabled, isFalse);
      expect(await preferences.isEnabled(), isFalse);
      expect(await store.read('pref_new_order_sound'), 'off');

      final again = NewOrderSoundViewModel(preferences);
      addTearDown(again.close);
      await again.load();
      expect(again.state.enabled, isFalse);

      await again.setEnabled(enabled: true);
      expect(await preferences.isEnabled(), isTrue);
    });
  });
}
