import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/store_new_order_sound_preferences.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/branch_pause_usecases.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/change_order_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/charge_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_staff_orders_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/staff_catalog_usecases.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/new_order_sound_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_products_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_profile_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_queue_views.dart';

import '../../helpers/fake_session_controller.dart';
import '../../helpers/fake_token_storage.dart';
import '../../helpers/staff_fixtures.dart';
import '../../helpers/staff_operation_fakes.dart';

Widget _app(Widget child, {List<BlocProvider> providers = const []}) =>
    MultiBlocProvider(
      providers: providers,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        home: child,
      ),
    );

void main() {
  group('entregar un pedido en línea pide el código', () {
    late FakeStaffRepository repository;
    late StaffOrdersViewModel vm;

    setUp(() {
      repository = FakeStaffRepository()
        ..orders = Success([
          staffOrder(id: 5, estado: StaffOrderStatus.listo, enLinea: true),
          staffOrder(id: 6, estado: StaffOrderStatus.listo),
        ]);
      vm = StaffOrdersViewModel(
        GetStaffOrdersUseCase(repository),
        ChangeOrderStatusUseCase(repository),
        ChargeOrderUseCase(repository),
        actorOf(StaffRole.cajero),
        refreshInterval: Duration.zero,
        now: () => staffBase,
      );
    });

    tearDown(() => vm.close());

    Future<void> pump(WidgetTester tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 2400);
      addTearDown(tester.view.reset);
      await vm.load();
      await tester.pumpWidget(
        _app(
          const StaffBoardView(),
          providers: [BlocProvider<StaffOrdersViewModel>.value(value: vm)],
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('abre el diálogo con teclado numérico y foco', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();

      expect(find.text('Código de retiro'), findsOneWidget);
      final field = tester.widget<TextField>(
        find.byKey(const Key('pickup_code_field')),
      );
      expect(field.keyboardType, TextInputType.number);
      expect(field.autofocus, isTrue);
      expect(repository.updates, isEmpty);
    });

    testWidgets('un código correcto entrega el pedido y cierra', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('pickup_code_field')),
        '4821',
      );
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(repository.updates.single.$1, 5);
      expect(repository.updates.single.$2.codigoRetiro, '4821');
      expect(find.byKey(const Key('pickup_code_field')), findsNothing);
    });

    testWidgets('solo acepta dígitos y un máximo de 4', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('pickup_code_field')),
        '4a8b2c1d9',
      );

      expect(find.text('4821'), findsOneWidget);
    });

    testWidgets('con menos de 4 dígitos avisa y no envía', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pickup_code_field')), '12');
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Escribe los 4 dígitos.'), findsOneWidget);
      expect(repository.updates, isEmpty);
    });

    testWidgets('si el código no coincide muestra el mensaje y no cierra', (
      tester,
    ) async {
      repository.action = const Failed(
        ServerFailure('El código de retiro no coincide', statusCode: 400),
      );
      await pump(tester);

      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('pickup_code_field')),
        '0000',
      );
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_field')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('El código de retiro no coincide'),
        ),
        findsOneWidget,
      );
      expect(repository.updates.single.$2.codigoRetiro, '0000');

      // Se puede corregir y reintentar en el mismo diálogo.
      repository.action = const Success(null);
      await tester.enterText(
        find.byKey(const Key('pickup_code_field')),
        '4821',
      );
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pickup_code_field')), findsNothing);
      expect(repository.updates.last.$2.codigoRetiro, '4821');
    });

    testWidgets('con 429 el diálogo pasa a bloqueado (rol no admin)', (
      tester,
    ) async {
      repository.action = const Failed(
        ServerFailure('Demasiados intentos', statusCode: 429),
      );
      await pump(tester);

      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('pickup_code_field')),
        '1111',
      );
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_field')), findsNothing);
      expect(
        find.text('Pide a un administrador que entregue este pedido'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('pickup_code_skip')), findsNothing);
    });

    testWidgets('cancelar el diálogo no entrega nada', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pickup_code_cancel')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_field')), findsNothing);
      expect(repository.updates, isEmpty);
    });

    testWidgets('un pedido presencial se entrega sin diálogo', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('advance_6_entregado')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_field')), findsNothing);
      expect(repository.updates.single.$1, 6);
      expect(repository.updates.single.$2.codigoRetiro, isNull);
    });
  });

  group('pestaña Productos (RF-99)', () {
    late FakeCatalogSource source;
    late FakeCatalogRepository repository;
    late StaffProductsViewModel products;
    late FakeBranchPauseRepository pauseRepository;
    late BranchPauseViewModel pause;

    setUp(() {
      source = FakeCatalogSource()
        ..result = const Success([
          StaffProduct(
            id: 1,
            nombre: 'Seco de pollo',
            disponible: true,
            categoria: 'Almuerzos',
            precio: 3.5,
          ),
          StaffProduct(
            id: 2,
            nombre: 'Limonada',
            disponible: false,
            categoria: 'Bebidas',
            precio: 1,
          ),
          StaffProduct(
            id: 3,
            nombre: 'Cebiche Mixto',
            disponible: true,
            categoria: 'Mariscos',
            precio: 6,
          ),
        ]);
      repository = FakeCatalogRepository();
      products = StaffProductsViewModel(
        GetStaffProductsUseCase(source),
        SetProductAvailabilityUseCase(repository),
        sucursalId: 1,
      );
      pauseRepository = FakeBranchPauseRepository();
      pause = BranchPauseViewModel(
        GetBranchPauseUseCase(pauseRepository),
        PauseBranchUseCase(pauseRepository),
        ResumeBranchUseCase(pauseRepository),
        sucursalId: 1,
        refreshInterval: Duration.zero,
      );
    });

    tearDown(() async {
      await products.close();
      await pause.close();
    });

    Future<void> pump(WidgetTester tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 2400);
      addTearDown(tester.view.reset);
      await products.load();
      await pause.load();
      await tester.pumpWidget(
        _app(
          const StaffProductsView(),
          providers: [
            BlocProvider<StaffProductsViewModel>.value(value: products),
            BlocProvider<BranchPauseViewModel>.value(value: pause),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    Switch switchOf(WidgetTester tester, int id) => tester.widget<Switch>(
      find.descendant(
        of: find.byKey(Key('staff_product_$id')),
        matching: find.byType(Switch),
      ),
    );

    testWidgets('lista los productos con los agotados arriba', (tester) async {
      await pump(tester);

      expect(find.text('Limonada'), findsOneWidget);
      expect(find.text('Agotado'), findsOneWidget);
      expect(find.text('Disponible'), findsNWidgets(2));
      expect(
        tester.getTopLeft(find.text('Limonada')).dy,
        lessThan(tester.getTopLeft(find.text('Seco de pollo')).dy),
      );
    });

    testWidgets('apagar el interruptor agota el producto y se guarda', (
      tester,
    ) async {
      await pump(tester);
      expect(switchOf(tester, 1).value, isTrue);

      await tester.tap(find.byKey(const Key('staff_product_1')));
      await tester.pumpAndSettle();

      expect(switchOf(tester, 1).value, isFalse);
      expect(repository.changes, [(1, false)]);
      expect(find.text('Agotado'), findsNWidgets(2));
    });

    testWidgets('si falla, el interruptor vuelve atrás con un aviso', (
      tester,
    ) async {
      repository.result = const Failed(ServerFailure('Sin permiso'));
      await pump(tester);

      await tester.tap(find.byKey(const Key('staff_product_1')));
      await tester.pumpAndSettle();

      expect(switchOf(tester, 1).value, isTrue);
      expect(find.text('Sin permiso'), findsOneWidget);
    });

    testWidgets('el buscador ignora tildes y mayúsculas', (tester) async {
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('staff_products_search')),
        'CEBICHE',
      );
      await tester.pumpAndSettle();

      expect(find.text('Cebiche Mixto'), findsOneWidget);
      expect(find.text('Limonada'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('staff_products_search')),
        'pizza',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Ningún producto coincide con «pizza».'),
        findsOneWidget,
      );
    });

    testWidgets('un error de carga ofrece reintentar', (tester) async {
      source.result = const Failed(NetworkFailure('sin red'));
      final failing = StaffProductsViewModel(
        GetStaffProductsUseCase(source),
        SetProductAvailabilityUseCase(repository),
        sucursalId: 1,
      );
      addTearDown(failing.close);
      await failing.load();
      await tester.pumpWidget(
        _app(
          const StaffProductsView(),
          providers: [
            BlocProvider<StaffProductsViewModel>.value(value: failing),
            BlocProvider<BranchPauseViewModel>.value(value: pause),
          ],
        ),
      );
      await tester.pumpAndSettle();

      source.result = const Success([
        StaffProduct(id: 9, nombre: 'Flan', disponible: true),
      ]);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Flan'), findsOneWidget);
    });

    testWidgets(
      '«Pausar pedidos» abre la hoja y pausa por los minutos elegidos',
      (tester) async {
        await pump(tester);

        await tester.tap(find.byKey(const Key('staff_pause_orders')));
        await tester.pumpAndSettle();

        expect(find.text('Pausar pedidos'), findsWidgets);
        for (final minutes in BranchPause.minuteOptions) {
          expect(find.byKey(Key('pause_minutes_$minutes')), findsOneWidget);
        }
        final field = tester.widget<TextField>(
          find.byKey(const Key('pause_reason')),
        );
        expect(field.maxLength, 80);

        await tester.tap(find.byKey(const Key('pause_minutes_30')));
        await tester.pump();
        await tester.enterText(
          find.byKey(const Key('pause_reason')),
          '  Falta de gas ',
        );
        pauseRepository.current = Success(
          BranchPause(
            until: DateTime.now().add(const Duration(minutes: 30)),
            reason: 'Falta de gas',
          ),
        );
        await tester.tap(find.byKey(const Key('pause_confirm')));
        await tester.pumpAndSettle();

        expect(pauseRepository.paused, [(30, 'Falta de gas')]);
        expect(find.byKey(const Key('staff_paused_banner')), findsOneWidget);
        expect(find.textContaining('Pedidos pausados hasta'), findsOneWidget);
        expect(find.text('Falta de gas'), findsOneWidget);
        // Con pausa vigente ya no se ofrece pausar de nuevo.
        expect(find.byKey(const Key('staff_pause_orders')), findsNothing);
      },
    );

    testWidgets('cerrar la hoja sin confirmar no pausa', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('staff_pause_orders')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(pauseRepository.paused, isEmpty);
    });

    testWidgets('con pausa vigente muestra el aviso y «Reanudar»', (
      tester,
    ) async {
      pauseRepository.current = Success(
        BranchPause(until: DateTime.now().add(const Duration(minutes: 20))),
      );
      await pump(tester);

      expect(find.byKey(const Key('staff_paused_banner')), findsOneWidget);

      pauseRepository.current = const Success(BranchPause.none);
      await tester.tap(find.byKey(const Key('staff_pause_resume')));
      await tester.pumpAndSettle();

      expect(pauseRepository.resumed, 1);
      expect(find.byKey(const Key('staff_paused_banner')), findsNothing);
      expect(find.byKey(const Key('staff_pause_orders')), findsOneWidget);
    });

    testWidgets('un error al pausar se avisa', (tester) async {
      pauseRepository.action = const Failed(ServerFailure('Sin permiso'));
      await pump(tester);

      await tester.tap(find.byKey(const Key('staff_pause_orders')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pause_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Sin permiso'), findsOneWidget);
      expect(find.byKey(const Key('staff_paused_banner')), findsNothing);
    });
  });

  group('cabecera de Cocina y Pedidos', () {
    late FakeStaffRepository repository;
    late StaffOrdersViewModel orders;
    late FakeBranchPauseRepository pauseRepository;
    late BranchPauseViewModel pause;

    setUp(() {
      repository = FakeStaffRepository();
      orders = StaffOrdersViewModel(
        GetStaffOrdersUseCase(repository),
        ChangeOrderStatusUseCase(repository),
        ChargeOrderUseCase(repository),
        actorOf(StaffRole.cocinero),
        refreshInterval: Duration.zero,
      );
      pauseRepository = FakeBranchPauseRepository();
      pause = BranchPauseViewModel(
        GetBranchPauseUseCase(pauseRepository),
        PauseBranchUseCase(pauseRepository),
        ResumeBranchUseCase(pauseRepository),
        sucursalId: 1,
        refreshInterval: Duration.zero,
      );
    });

    tearDown(() async {
      await orders.close();
      await pause.close();
    });

    Future<void> pump(WidgetTester tester, Widget view) async {
      await orders.load();
      await pause.load();
      await tester.pumpWidget(
        _app(
          view,
          providers: [
            BlocProvider<StaffOrdersViewModel>.value(value: orders),
            BlocProvider<BranchPauseViewModel>.value(value: pause),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Cocina ofrece pausar desde la barra y muestra el aviso', (
      tester,
    ) async {
      await pump(tester, const KitchenView(pauseControls: true));
      expect(find.byKey(const Key('staff_pause_action')), findsOneWidget);

      pauseRepository.current = Success(
        BranchPause(
          until: DateTime.now().add(const Duration(minutes: 10)),
          reason: 'Falta de gas',
        ),
      );
      await tester.tap(find.byKey(const Key('staff_pause_action')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pause_confirm')));
      await tester.pumpAndSettle();

      expect(pauseRepository.paused, [(10, null)]);
      expect(find.byKey(const Key('staff_paused_banner')), findsOneWidget);
      expect(find.byKey(const Key('staff_pause_action')), findsNothing);
    });

    testWidgets('Pedidos (caja) también muestra el aviso con «Reanudar»', (
      tester,
    ) async {
      pauseRepository.current = Success(
        BranchPause(until: DateTime.now().add(const Duration(minutes: 10))),
      );
      await pump(tester, const StaffBoardView(pauseControls: true));

      expect(find.byKey(const Key('staff_paused_banner')), findsOneWidget);
      expect(find.byKey(const Key('staff_pause_resume')), findsOneWidget);
    });

    testWidgets('sin pauseControls no hay nada de pausa', (tester) async {
      await pump(tester, const KitchenView());

      expect(find.byKey(const Key('staff_pause_action')), findsNothing);
      expect(find.byKey(const Key('staff_paused_banner')), findsNothing);
    });
  });

  group('interruptor «Sonido de pedidos nuevos»', () {
    late SessionCubit session;

    setUp(() => session = createTestSessionCubit(FakeTokenStorage()));
    tearDown(() => session.close());

    Future<(NewOrderSoundViewModel, MemoryKeyValueStore)> pump(
      WidgetTester tester, {
      bool showSwitch = true,
      Map<String, String>? initial,
    }) async {
      final store = MemoryKeyValueStore(initial);
      final vm = NewOrderSoundViewModel(StoreNewOrderSoundPreferences(store));
      addTearDown(vm.close);
      await vm.load();
      await tester.pumpWidget(
        _app(
          StaffProfileView(showSoundSwitch: showSwitch),
          providers: [
            BlocProvider<SessionCubit>.value(value: session),
            BlocProvider<NewOrderSoundViewModel>.value(value: vm),
          ],
        ),
      );
      await tester.pumpAndSettle();
      return (vm, store);
    }

    testWidgets('está activado por defecto y se apaga y guarda', (
      tester,
    ) async {
      final (vm, store) = await pump(tester);

      expect(find.text('Sonido de pedidos nuevos'), findsOneWidget);
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('staff_sound_switch')))
            .value,
        isTrue,
      );

      await tester.tap(find.byKey(const Key('staff_sound_switch')));
      await tester.pumpAndSettle();

      expect(vm.state.enabled, isFalse);
      expect(await store.read('pref_new_order_sound'), 'off');
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('staff_sound_switch')))
            .value,
        isFalse,
      );
    });

    testWidgets('recuerda el valor guardado en el teléfono', (tester) async {
      await pump(tester, initial: {'pref_new_order_sound': 'off'});

      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('staff_sound_switch')))
            .value,
        isFalse,
      );
    });

    testWidgets('sin showSoundSwitch (mesero) no aparece', (tester) async {
      await pump(tester, showSwitch: false);

      expect(find.byKey(const Key('staff_sound_switch')), findsNothing);
    });
  });
}
