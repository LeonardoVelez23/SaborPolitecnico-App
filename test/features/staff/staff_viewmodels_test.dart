import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/take_order_product.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_menu_source.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/change_order_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/charge_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_staff_orders_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_take_order_menu_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/place_table_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_viewmodel.dart';

import '../../helpers/staff_fixtures.dart';

class _Menu implements StaffMenuSource {
  Result<List<TakeOrderProduct>> result = const Success([
    TakeOrderProduct(
      id: 7,
      nombre: 'Seco de pollo',
      precio: 3.5,
      stock: 2,
      categoria: 'Almuerzos',
    ),
    TakeOrderProduct(
      id: 8,
      nombre: 'Limonada',
      precio: 1,
      stock: 0,
      categoria: 'Bebidas',
    ),
  ]);

  @override
  Future<Result<List<TakeOrderProduct>>> load(int sucursalId) async => result;
}

void main() {
  late FakeStaffRepository repository;

  setUp(() => repository = FakeStaffRepository());

  StaffOrdersViewModel ordersViewModel(StaffRole role) => StaffOrdersViewModel(
    GetStaffOrdersUseCase(repository),
    ChangeOrderStatusUseCase(repository),
    ChargeOrderUseCase(repository),
    actorOf(role),
    refreshInterval: Duration.zero,
    now: () => staffBase,
  );

  group('StaffOrdersViewModel', () {
    test('carga los pedidos; caja también los pagos', () async {
      repository.orders = Success([staffOrder(id: 1)]);
      final cajero = ordersViewModel(StaffRole.cajero);
      addTearDown(cajero.close);
      await cajero.load();
      expect(cajero.state.status, StaffOrdersStatus.ready);
      expect(cajero.state.paymentsKnown, isTrue);
      expect(cajero.state.updatedAt, staffBase);
      expect(repository.getPaymentsCalls, 1);

      final cocinero = ordersViewModel(StaffRole.cocinero);
      addTearDown(cocinero.close);
      await cocinero.load();
      expect(cocinero.state.paymentsKnown, isFalse);
      expect(repository.getPaymentsCalls, 1);
    });

    test('un error en la primera carga se muestra; en una recarga no borra '
        'los datos', () async {
      repository.orders = const Failed(NetworkFailure('sin red'));
      final vm = ordersViewModel(StaffRole.mesero);
      addTearDown(vm.close);
      await vm.load();
      expect(vm.state.status, StaffOrdersStatus.failure);

      repository.orders = Success([staffOrder(id: 1)]);
      await vm.load();
      repository.orders = const Failed(NetworkFailure('sin red'));
      await vm.load();
      expect(vm.state.status, StaffOrdersStatus.ready);
      expect(vm.state.orders, hasLength(1));
    });

    test('avanzar recarga la lista; un rechazo queda para avisarlo', () async {
      final listo = staffOrder(id: 3, estado: StaffOrderStatus.listo);
      repository.orders = Success([listo]);
      final vm = ordersViewModel(StaffRole.mesero);
      addTearDown(vm.close);
      await vm.load();

      expect(await vm.changeStatus(listo, StaffOrderStatus.entregado), isTrue);
      expect(repository.getOrdersCalls, 2);
      expect(vm.state.busyIds, isEmpty);

      repository.action = const Failed(ServerFailure('No tiene permisos'));
      expect(await vm.changeStatus(listo, StaffOrderStatus.entregado), isFalse);
      expect(vm.state.actionFailure, const ServerFailure('No tiene permisos'));
      vm.clearActionFailure();
      expect(vm.state.actionFailure, isNull);
    });
  });

  group('TakeOrderViewModel', () {
    late _Menu menu;

    TakeOrderViewModel takeOrder() => TakeOrderViewModel(
      GetTakeOrderMenuUseCase(menu),
      PlaceTableOrderUseCase(repository),
      sucursalId: 1,
      tableId: 4,
    );

    setUp(() => menu = _Menu());

    test('suma hasta el stock y no agrega agotados', () async {
      final vm = takeOrder();
      addTearDown(vm.close);
      await vm.load();
      final [seco, limonada] = vm.state.products;

      vm
        ..add(seco)
        ..add(seco)
        ..add(seco)
        ..add(limonada);
      expect(vm.state.quantities, {7: 2});
      expect(vm.state.total, 7);
      vm.remove(seco);
      expect(vm.state.units, 1);
    });

    test('envía la ronda de la mesa', () async {
      final vm = takeOrder();
      addTearDown(vm.close);
      await vm.load();
      vm.add(vm.state.products.first);

      await vm.submit();

      expect(vm.state.status, TakeOrderStatus.placed);
      expect(repository.placed.single.$1, 4);
      expect(repository.placed.single.$2, {7: 1});
    });

    test('si el servidor rechaza, se puede corregir y reintentar', () async {
      repository.action = const Failed(ServerFailure('Stock insuficiente'));
      final vm = takeOrder();
      addTearDown(vm.close);
      await vm.load();
      vm.add(vm.state.products.first);

      await vm.submit();

      expect(vm.state.status, TakeOrderStatus.ready);
      expect(vm.state.failure, const ServerFailure('Stock insuficiente'));
      expect(vm.state.units, 1);
    });

    test('un error al cargar el menú se muestra', () async {
      menu.result = const Failed(NetworkFailure('sin red'));
      final vm = takeOrder();
      addTearDown(vm.close);
      await vm.load();
      expect(vm.state.status, TakeOrderStatus.failure);
    });
  });
}
