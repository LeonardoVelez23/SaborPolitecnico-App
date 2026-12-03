import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_viewmodel.dart';

import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';

import '../helpers/biometric_fakes.dart';
import '../helpers/fake_token_storage.dart';
import '../helpers/platform_fixtures.dart';
import '../helpers/staff_fixtures.dart';

/// Abre la app con la sesión de un empleado de [rol] (RF-54, CA-55).
Future<FakeStaffRepository> startAsStaff(
  WidgetTester tester,
  String rol, {
  int? sucursalId = 1,
  List<StaffOrder> orders = const [],
  String? cargo,
  PlatformRepository? platform,
}) async {
  configureDependencies(
    tokenStorage: FakeTokenStorage(),
    biometricAuthenticator: FakeBiometricAuthenticator(available: false),
    biometricStorage: FakeBiometricStorage(),
  );
  final repository = FakeStaffRepository()
    ..orders = Success(orders)
    ..tables = const Success([
      DiningTable(
        id: 4,
        nombre: 'Mesa 4',
        ocupada: true,
        pedidosAbiertos: 1,
        totalPendiente: 5,
      ),
    ]);
  // Sin recarga periódica: la prueba no deja temporizadores pendientes.
  sl
    ..unregister<StaffRepository>()
    ..registerSingleton<StaffRepository>(repository)
    ..unregister<StaffOrdersViewModel>()
    ..registerFactoryParam<StaffOrdersViewModel, StaffActor, void>(
      (actor, _) => StaffOrdersViewModel(
        sl(),
        sl(),
        sl(),
        actor,
        refreshInterval: Duration.zero,
      ),
    )
    ..unregister<TablesViewModel>()
    ..registerFactoryParam<TablesViewModel, int, void>(
      (id, _) => TablesViewModel(sl(), id, refreshInterval: Duration.zero),
    );
  if (platform != null) {
    sl
      ..unregister<PlatformRepository>()
      ..registerSingleton<PlatformRepository>(platform);
  }
  await tester.pumpWidget(const SaborPolitecnicoApp());
  await sl<SessionCubit>().start(
    'jwt',
    user: SessionUser(
      id: 9,
      rol: rol,
      nombre: 'Sofía Ramírez',
      sucursalId: sucursalId,
      cargo: cargo,
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void staffTest(String description, WidgetTesterCallback body) =>
    testWidgets(description, (tester) async {
      await body(tester);
      await sl<SessionCubit>().close();
    });

void main() {
  tearDown(sl.reset);

  Finder tab(StaffTab t) => find.byKey(Key('staff_tab_${t.name}'));

  staffTest('el mesero ve Mesas, Listos y Perfil, y entrega un pedido', (
    tester,
  ) async {
    final repository = await startAsStaff(
      tester,
      'mesero',
      orders: [staffOrder(id: 3, estado: StaffOrderStatus.listo, mesa: mesa4)],
    );

    expect(tab(StaffTab.mesas), findsOneWidget);
    expect(tab(StaffTab.listos), findsOneWidget);
    expect(tab(StaffTab.perfil), findsOneWidget);
    expect(tab(StaffTab.cocina), findsNothing);
    expect(find.text('Mesa 4'), findsOneWidget);

    await tester.tap(tab(StaffTab.listos));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('advance_3_entregado')));
    await tester.pumpAndSettle();

    expect(repository.updates.single.$2.estado, StaffOrderStatus.entregado);
    expect(find.byKey(const Key('cancel_3')), findsNothing);
    expect(find.byKey(const Key('charge_3')), findsNothing);
  });

  staffTest('el cocinero ve la cola de cocina e inicia la preparación', (
    tester,
  ) async {
    final repository = await startAsStaff(
      tester,
      'cocinero',
      orders: [
        staffOrder(id: 1, mesa: mesa4),
        staffOrder(id: 2, estado: StaffOrderStatus.listo),
      ],
    );

    expect(tab(StaffTab.cocina), findsOneWidget);
    expect(tab(StaffTab.mesas), findsNothing);
    expect(find.byKey(const Key('staff_order_1')), findsOneWidget);
    expect(find.byKey(const Key('staff_order_2')), findsNothing);

    await tester.tap(find.byKey(const Key('advance_1_enPreparacion')));
    await tester.pumpAndSettle();

    expect(
      repository.updates.single.$2,
      const StaffOrderUpdate(
        estado: StaffOrderStatus.enPreparacion,
        empleadoId: 9,
        preparacionId: 9,
      ),
    );
  });

  staffTest('caja cobra un pedido con efectivo', (tester) async {
    final repository = await startAsStaff(
      tester,
      'cajero',
      orders: [staffOrder(id: 5, estado: StaffOrderStatus.entregado)],
    );

    await tester.tap(find.byKey(const Key('charge_5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('charge_confirm')));
    await tester.pumpAndSettle();

    expect(repository.registered.single.$1, 5);
    expect(repository.registered.single.$2, StaffPaymentMethod.efectivo);
    expect(find.byKey(const Key('charge_confirm')), findsNothing);
  });

  staffTest('el personal sin sucursal ve el aviso en Mesas', (tester) async {
    await startAsStaff(tester, 'mesero', sucursalId: null);

    expect(find.text('Sin sucursal asignada'), findsOneWidget);
  });

  staffTest('cerrar sesión vuelve al login', (tester) async {
    await startAsStaff(tester, 'cocinero');

    await tester.tap(tab(StaffTab.perfil));
    await tester.pumpAndSettle();
    expect(find.text('Sofía Ramírez'), findsOneWidget);
    await tester.tap(find.byKey(const Key('staff_logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('staff_logout_confirm')));
    await tester.pumpAndSettle();

    expect(sl<SessionCubit>().state, SessionStatus.unauthenticated);
    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });

  group('cargo y alcance', () {
    staffTest('cargo admin: administrador de sucursal con su sucursal', (
      tester,
    ) async {
      await startAsStaff(tester, 'admin', cargo: 'admin');
      expect(tab(StaffTab.restaurantes), findsNothing);
      await tester.tap(tab(StaffTab.perfil));
      await tester.pumpAndSettle();
      expect(find.text('Administrador de sucursal'), findsOneWidget);
      expect(find.text('Sucursal #1'), findsOneWidget);
    });

    staffTest('admin de restaurante: todas las sucursales y panel web', (
      tester,
    ) async {
      await startAsStaff(
        tester,
        'admin',
        cargo: 'admin_restaurante',
        sucursalId: null,
      );
      expect(tab(StaffTab.pedidos), findsOneWidget);
      expect(tab(StaffTab.restaurantes), findsNothing);
      await tester.tap(tab(StaffTab.perfil));
      await tester.pumpAndSettle();
      expect(find.text('Administrador de restaurante'), findsOneWidget);
      expect(
        find.text('Todas las sucursales de tu restaurante'),
        findsOneWidget,
      );
      expect(find.textContaining('gestión completa'), findsOneWidget);
      expect(find.text('Sin sucursal asignada'), findsNothing);
    });

    staffTest('superadmin: solo Restaurantes y Perfil, con la lista', (
      tester,
    ) async {
      final platform = FakePlatformRepository()
        ..restaurants = [
          restaurant(
            1,
            nombre: 'Sabor Politécnico',
            membership: MembershipStatus.porVencer,
            dias: 3,
            venceEn: DateTime(2026, 12, 6),
          ),
        ];
      await startAsStaff(
        tester,
        'admin',
        cargo: 'superadmin',
        sucursalId: null,
        platform: platform,
      );
      expect(tab(StaffTab.restaurantes), findsOneWidget);
      expect(tab(StaffTab.perfil), findsOneWidget);
      expect(tab(StaffTab.pedidos), findsNothing);
      expect(tab(StaffTab.mesas), findsNothing);
      expect(find.text('Vence en 3 días'), findsOneWidget);

      // Detalle y vuelta.
      await tester.tap(find.byKey(const Key('restaurant_1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('action_renew')), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(tab(StaffTab.perfil));
      await tester.pumpAndSettle();
      expect(find.text('Superadministrador'), findsOneWidget);
      expect(find.text('Toda la plataforma'), findsOneWidget);
      expect(find.textContaining('gestión completa'), findsOneWidget);
      expect(find.text('Sin sucursal asignada'), findsNothing);
    });
  });
}
