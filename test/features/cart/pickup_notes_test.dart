import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:sabor_politecnico/features/cart/data/models/cart_model.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/reorder.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/cart_sync_usecases.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/views/cart_view.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/pickup_section.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

const almuerzo = CartProduct(
  id: 1,
  nombre: 'Almuerzo',
  precio: 2.5,
  stock: 10,
  sucursalId: 1,
);
const jugo = CartProduct(
  id: 2,
  nombre: 'Jugo',
  precio: 1,
  stock: 3,
  sucursalId: 1,
);

final now = DateTime(2026, 12, 8, 12);

class _MockRepository extends Mock implements CartRepository {}

class _MockLoad extends Mock implements LoadCartUseCase {}

class _MockSave extends Mock implements SaveCartUseCase {}

Map<String, Object?> _itemJson(int id, {Object? nota}) => {
  'producto_id': id,
  'cantidad': 2,
  'nota': ?nota,
  'producto': {
    'id': id,
    'nombre': 'Producto $id',
    'precio': 2.5,
    'cantidad_disponible': 10,
    'estado': 'disponible',
  },
};

void main() {
  setUpAll(() {
    registerFallbackValue(const Cart());
    registerFallbackValue(OrderMode.enLinea);
  });

  group('reglas de la hora de retiro (puras)', () {
    PickupInfo info({bool open = true, bool Function(DateTime)? at}) =>
        PickupInfo(isOpenNow: open, isOpenAt: at);

    test('lo antes posible solo vale con el local abierto', () {
      expect(PickupRules.validate(null, now: now), isNull);
      expect(
        PickupRules.validate(null, now: now, info: info(open: false)),
        MessageCode.pickupClosedNow,
      );
    });

    test('mínimo 15 minutos y máximo 24 horas', () {
      MessageCode? at(Duration d) => PickupRules.validate(now.add(d), now: now);

      expect(at(const Duration(minutes: 14)), MessageCode.pickupTooSoon);
      expect(at(const Duration(minutes: 15)), isNull);
      expect(at(const Duration(hours: 24)), isNull);
      expect(
        at(const Duration(hours: 24, minutes: 1)),
        MessageCode.pickupTooFar,
      );
    });

    test('con horario, la hora debe caer en un tramo abierto', () {
      final i = info(at: (t) => t.hour >= 13 && t.hour < 16);

      expect(
        PickupRules.validate(DateTime(2026, 12, 8, 14), now: now, info: i),
        isNull,
      );
      expect(
        PickupRules.validate(DateTime(2026, 12, 8, 17), now: now, info: i),
        MessageCode.pickupOutsideHours,
      );
    });

    test('la primera hora ofrecida son 15 min después, a múltiplos de 5', () {
      expect(
        PickupRules.earliest(DateTime(2026, 12, 8, 12, 2)),
        DateTime(2026, 12, 8, 12, 20),
      );
      expect(
        PickupRules.earliest(DateTime(2026, 12, 8, 12, 5)),
        DateTime(2026, 12, 8, 12, 20),
      );
      expect(
        PickupRules.earliest(DateTime(2026, 12, 8, 23, 50)),
        DateTime(2026, 12, 9, 0, 5),
      );
    });

    test('at arma hoy o mañana a una hora', () {
      expect(
        PickupRules.at(now, tomorrow: true, hour: 8, minute: 30),
        DateTime(2026, 12, 9, 8, 30),
      );
      expect(
        PickupRules.at(
          DateTime(2026, 12, 31),
          tomorrow: true,
          hour: 1,
          minute: 0,
        ),
        DateTime(2027, 1, 1, 1),
      );
    });
  });

  group('notas del carrito', () {
    test('se guardan, se conservan al cambiar la cantidad y se quitan', () {
      var cart = const Cart()
          .add(almuerzo)
          .add(jugo)
          .setNote(1, '  sin cebolla ');

      expect(cart.noteOf(1), 'sin cebolla');
      expect(cart.noteOf(2), isNull);
      cart = cart.setQuantity(almuerzo, 4);
      expect(cart.noteOf(1), 'sin cebolla');
      expect(cart.items.first.hasNote, isTrue);

      expect(cart.setNote(1, '   ').noteOf(1), isNull);
      expect(cart.setNote(1, null).noteOf(1), isNull);
      // Un producto que no está no cambia nada.
      expect(cart.setNote(99, 'x'), cart);
    });

    test('se recortan a 140 caracteres', () {
      final cart = const Cart().add(almuerzo).setNote(1, 'a' * 200);
      expect(cart.noteOf(1)!.length, Cart.maxNota);
      expect(Cart.maxNota, 140);
    });

    test('al combinar con lo guardado mandan las notas locales', () {
      final local = const Cart().add(almuerzo).setNote(1, 'local');
      final saved = const Cart().add(almuerzo).setNote(1, 'servidor').add(jugo);

      final merged = local.mergedWith(saved);

      expect(merged.noteOf(1), 'local');
      expect(merged.quantityOf(2), 1);
    });

    test('el modelo lee y escribe la nota solo si existe', () {
      final cart = CartModel.fromJson({
        'items': [_itemJson(1, nota: ' sin picante '), _itemJson(2)],
      });

      expect(cart.noteOf(1), 'sin picante');
      expect(cart.noteOf(2), isNull);
      expect(CartModel.toJson(cart), {
        'items': [
          {'producto_id': 1, 'cantidad': 2, 'nota': 'sin picante'},
          {'producto_id': 2, 'cantidad': 2},
        ],
      });
      // Un valor que no es texto se ignora.
      expect(
        CartModel.fromJson({
          'items': [_itemJson(1, nota: 5)],
        }).noteOf(1),
        isNull,
      );
    });

    test('PUT carrito envía la nota', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': {
            'items': [_itemJson(1, nota: 'sin cebolla')],
          },
        },
      );

      final saved = await CartRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).saveCart(const Cart().add(almuerzo).setNote(1, 'sin cebolla'));

      expect(adapter.lastRequest!.method, 'PUT');
      expect(adapter.lastRequest!.data, {
        'items': [
          {'producto_id': 1, 'cantidad': 1, 'nota': 'sin cebolla'},
        ],
      });
      expect(saved.noteOf(1), 'sin cebolla');
    });
  });

  group('crear pedido con hora y notas', () {
    Future<StubAdapter> post(OrderMode mode, {DateTime? pickupAt}) async {
      final adapter = StubAdapter(
        statusCode: 201,
        body: {
          'success': true,
          'data': {'id': 5, 'valor_total': 2.5},
        },
      );
      await CartRemoteDataSourceImpl(apiClientWith(adapter)).placeOrder(
        const Cart().add(almuerzo).setNote(1, 'sin cebolla').add(jugo),
        mode,
        pickupAt: pickupAt,
      );
      return adapter;
    }

    test(
      'POST pedidos lleva hora_retiro con zona y la nota de cada línea',
      () async {
        final at = DateTime.utc(2026, 12, 8, 18, 30);
        final adapter = await post(OrderMode.enLinea, pickupAt: at);

        expect(adapter.lastRequest!.data, {
          'modalidad': 'en línea',
          'hora_retiro': '2026-12-08T18:30:00.000Z',
          'detalles': [
            {'producto_id': 1, 'cantidad': 1, 'nota': 'sin cebolla'},
            {'producto_id': 2, 'cantidad': 1},
          ],
        });
      },
    );

    test('sin hora no envía hora_retiro; presencial nunca la envía', () async {
      final asap = await post(OrderMode.enLinea);
      expect(asap.lastRequest!.data, isNot(contains('hora_retiro')));

      final dineIn = await post(
        OrderMode.presencial,
        pickupAt: DateTime.utc(2026, 12, 8, 18, 30),
      );
      expect(dineIn.lastRequest!.data, isNot(contains('hora_retiro')));
    });

    group('caso de uso', () {
      late _MockRepository repository;
      late PlaceOrderUseCase place;
      final cart = const Cart().add(almuerzo);

      setUp(() {
        repository = _MockRepository();
        place = PlaceOrderUseCase(repository);
        when(
          () => repository.placeOrder(
            any(),
            any(),
            pickupAt: any(named: 'pickupAt'),
          ),
        ).thenAnswer(
          (_) async => const Success(PlacedOrder(id: 1, total: 2.5)),
        );
      });

      test('valida antes de llamar al servidor', () async {
        final tooSoon = await place(
          cart,
          OrderMode.enLinea,
          pickupAt: now.add(const Duration(minutes: 5)),
          now: now,
        );
        final closed = await place(
          cart,
          OrderMode.enLinea,
          pickup: const PickupInfo(isOpenNow: false),
          now: now,
        );

        expect((tooSoon as Failed).failure.code, MessageCode.pickupTooSoon);
        expect((closed as Failed).failure.code, MessageCode.pickupClosedNow);
        verifyNever(
          () => repository.placeOrder(
            any(),
            any(),
            pickupAt: any(named: 'pickupAt'),
          ),
        );
      });

      test('envía la hora válida; presencial ignora hora y horario', () async {
        final at = now.add(const Duration(hours: 1));
        await place(cart, OrderMode.enLinea, pickupAt: at, now: now);
        await place(
          cart,
          OrderMode.presencial,
          pickupAt: at,
          pickup: const PickupInfo(isOpenNow: false),
          now: now,
        );

        verifyInOrder([
          () => repository.placeOrder(any(), OrderMode.enLinea, pickupAt: at),
          () => repository.placeOrder(any(), OrderMode.presencial),
        ]);
      });
    });
  });

  group('CartViewModel', () {
    late _MockRepository repository;
    late _MockLoad load;
    late _MockSave save;
    late CartViewModel viewModel;

    setUp(() {
      repository = _MockRepository();
      load = _MockLoad();
      save = _MockSave();
      when(load.call).thenAnswer((_) async => const Success(Cart()));
      when(() => save(any())).thenAnswer((_) async => const Success(null));
      when(
        () => repository.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
        ),
      ).thenAnswer((_) async => const Success(PlacedOrder(id: 8, total: 2.5)));
      viewModel = CartViewModel(
        PlaceOrderUseCase(repository),
        load,
        save,
        saveDelay: Duration.zero,
        clock: () => now,
      );
    });

    tearDown(() => viewModel.close());

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 5));

    test('una nota se guarda en el servidor junto con el carrito', () async {
      viewModel
        ..add(almuerzo)
        ..setNote(1, 'sin cebolla');
      await settle();

      final saved = verify(() => save(captureAny())).captured.last as Cart;
      expect(saved.noteOf(1), 'sin cebolla');
    });

    test(
      'envía la hora elegida y, tras el pedido, vuelve a lo antes posible',
      () async {
        final at = now.add(const Duration(hours: 2));
        viewModel
          ..add(almuerzo)
          ..selectPickup(at);
        expect(viewModel.state.pickupAt, at);

        await viewModel.placeOrder();

        verify(
          () => repository.placeOrder(any(), OrderMode.enLinea, pickupAt: at),
        ).called(1);
        expect(viewModel.state.pickupAt, isNull);
      },
    );

    test(
      'una hora inválida o el local cerrado no llegan al servidor',
      () async {
        viewModel
          ..add(almuerzo)
          ..selectPickup(now.add(const Duration(minutes: 3)));
        await viewModel.placeOrder();
        expect(viewModel.state.error!.code, MessageCode.pickupTooSoon);

        viewModel.selectPickup(null);
        await viewModel.placeOrder(pickup: const PickupInfo(isOpenNow: false));
        expect(viewModel.state.error!.code, MessageCode.pickupClosedNow);
        verifyNever(
          () => repository.placeOrder(
            any(),
            any(),
            pickupAt: any(named: 'pickupAt'),
          ),
        );
      },
    );

    test(
      'pedir de nuevo suma a lo que hay, conserva notas y deja el resumen',
      () {
        viewModel.add(almuerzo);
        const notice = ReorderNotice(added: 2, unavailable: ['Sopa']);

        viewModel.applyReorder([
          const ReorderItem(product: almuerzo, cantidad: 2, nota: 'sin sal'),
          const ReorderItem(product: jugo, cantidad: 1),
        ], notice);

        expect(viewModel.state.cart.quantityOf(1), 3);
        expect(viewModel.state.cart.noteOf(1), 'sin sal');
        expect(viewModel.state.cart.quantityOf(2), 1);
        expect(viewModel.state.reorderNotice, notice);

        viewModel.dismissReorderNotice();
        expect(viewModel.state.reorderNotice, isNull);
      },
    );

    test('pedir de nuevo con replace vacía el carrito anterior', () {
      viewModel.add(jugo);

      viewModel.applyReorder(
        [const ReorderItem(product: almuerzo, cantidad: 1)],
        const ReorderNotice(added: 1),
        replace: true,
      );

      expect(viewModel.state.cart.items.map((i) => i.product.id), [1]);
    });
  });

  group('CartView', () {
    late _MockRepository repository;
    late CartViewModel viewModel;
    late List<DateTime?> picks;
    DateTime? picked;

    setUp(() {
      repository = _MockRepository();
      picks = [];
      picked = now.add(const Duration(hours: 1, minutes: 30));
      final load = _MockLoad();
      final save = _MockSave();
      when(load.call).thenAnswer((_) async => const Success(Cart()));
      when(() => save(any())).thenAnswer((_) async => const Success(null));
      when(
        () => repository.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
        ),
      ).thenAnswer((_) async => const Success(PlacedOrder(id: 8, total: 2.5)));
      viewModel = CartViewModel(
        PlaceOrderUseCase(repository),
        load,
        save,
        saveDelay: Duration.zero,
        clock: () => now,
      )..add(almuerzo);
    });

    tearDown(() => viewModel.close());

    Future<void> pump(
      WidgetTester tester, {
      PickupInfo info = const PickupInfo(estimatedMinutes: 15),
    }) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => CartView(
              pickupInfoOf: (_) => info,
              clock: () => now,
              pickPickup: (_, _, initial) async {
                picks.add(initial);
                return picked;
              },
            ),
          ),
          GoRoute(
            path: '/pedidos/:id',
            builder: (_, _) => const Scaffold(body: Text('detalle')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        BlocProvider.value(
          value: viewModel,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> placeOrder(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(const Key('cart_place_order')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cart_place_order')));
      await tester.pumpAndSettle();
    }

    testWidgets('por defecto es «Lo antes posible» con el tiempo estimado', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('¿Cuándo lo retiras?'), findsOneWidget);
      expect(find.text('Lo antes posible'), findsOneWidget);
      expect(find.text('Programar'), findsOneWidget);
      expect(find.text('Listo en unos 15 min'), findsOneWidget);
      final options = tester.widget<SegmentedButton<bool>>(
        find.byKey(const Key('cart_pickup_options')),
      );
      expect(options.selected, {false});
    });

    testWidgets('sin tiempo estimado explica que se prepara al llegar', (
      tester,
    ) async {
      await pump(tester, info: const PickupInfo());

      expect(find.text('Lo preparan apenas llegue tu pedido.'), findsOneWidget);
    });

    testWidgets('Programar abre el selector, muestra la hora y la envía', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.text('Programar'));
      await tester.pumpAndSettle();

      expect(picks, hasLength(1));
      expect(viewModel.state.pickupAt, picked);
      expect(find.textContaining('Retiro: Hoy a las'), findsOneWidget);
      expect(find.byKey(const Key('cart_pickup_change')), findsOneWidget);
      expect(find.byKey(const Key('cart_pickup_problem')), findsNothing);

      await placeOrder(tester);

      verify(
        () => repository.placeOrder(any(), OrderMode.enLinea, pickupAt: picked),
      ).called(1);
    });

    testWidgets('si se cierra el selector sin elegir, sigue lo antes posible', (
      tester,
    ) async {
      picked = null;
      await pump(tester);

      await tester.tap(find.text('Programar'));
      await tester.pumpAndSettle();

      expect(viewModel.state.pickupAt, isNull);
      expect(find.text('Listo en unos 15 min'), findsOneWidget);
    });

    testWidgets(
      '«Cambiar hora» vuelve a abrir el selector con la hora actual',
      (tester) async {
        await pump(tester);
        await tester.tap(find.text('Programar'));
        await tester.pumpAndSettle();
        picked = now.add(const Duration(hours: 3));

        await tester.tap(find.byKey(const Key('cart_pickup_change')));
        await tester.pumpAndSettle();

        expect(picks.last, now.add(const Duration(hours: 1, minutes: 30)));
        expect(viewModel.state.pickupAt, picked);
      },
    );

    testWidgets('con el local cerrado «Lo antes posible» no está disponible', (
      tester,
    ) async {
      await pump(tester, info: const PickupInfo(isOpenNow: false));

      expect(
        find.text(
          'Este local está cerrado ahora. Programa una hora de retiro.',
        ),
        findsOneWidget,
      );
      final options = tester.widget<SegmentedButton<bool>>(
        find.byKey(const Key('cart_pickup_options')),
      );
      expect(options.selected, isEmpty);
      expect(options.segments.first.enabled, isFalse);

      // Pedir sin programar no llega al servidor y explica por qué.
      await placeOrder(tester);
      expect(
        find.text('El local está cerrado ahora. Programa una hora de retiro.'),
        findsOneWidget,
      );
      verifyNever(
        () => repository.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
        ),
      );

      // Programar sí deja pedir.
      await tester.tap(find.text('Programar'));
      await tester.pumpAndSettle();
      await placeOrder(tester);
      verify(
        () => repository.placeOrder(any(), OrderMode.enLinea, pickupAt: picked),
      ).called(1);
    });

    testWidgets('una hora fuera del horario o muy cercana se marca en rojo', (
      tester,
    ) async {
      picked = now.add(const Duration(minutes: 5));
      await pump(tester);
      await tester.tap(find.text('Programar'));
      await tester.pumpAndSettle();

      expect(
        find.text('Elige una hora con al menos 15 minutos de anticipación.'),
        findsOneWidget,
      );

      picked = now.add(const Duration(hours: 5));
      await pump(tester, info: PickupInfo(isOpenAt: (t) => t.hour < 13));
      await tester.tap(find.byKey(const Key('cart_pickup_change')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'El local está cerrado a esa hora. Elige una hora dentro de su horario.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('«Consumir aquí» no ofrece hora de retiro', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Consumir aquí'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cart_pickup')), findsNothing);
    });

    testWidgets('agrega, edita y quita la nota de un producto', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      const key = Key('cart_note_1');
      expect(find.text('Agregar nota'), findsOneWidget);
      expect(tester.getSize(find.byKey(key)).height, greaterThanOrEqualTo(48));

      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
      expect(find.text('Nota para la cocina'), findsOneWidget);
      expect(find.text('Ej.: sin cebolla'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('cart_note_field')),
        'sin cebolla',
      );
      await tester.tap(find.byKey(const Key('cart_note_save')));
      await tester.pumpAndSettle();

      expect(viewModel.state.cart.noteOf(1), 'sin cebolla');
      expect(find.text('Nota: sin cebolla'), findsOneWidget);
      expect(find.text('Editar nota'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Nota: sin cebolla')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
      expect(find.text('sin cebolla'), findsOneWidget);
      await tester.tap(find.byKey(const Key('cart_note_remove')));
      await tester.pumpAndSettle();

      expect(viewModel.state.cart.noteOf(1), isNull);
      expect(find.text('Agregar nota'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('la nota admite hasta 140 caracteres y muestra el contador', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('cart_note_1')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('cart_note_field')),
        'a' * 200,
      );
      await tester.pump();

      expect(find.text('140/140'), findsOneWidget);
      await tester.tap(find.byKey(const Key('cart_note_save')));
      await tester.pumpAndSettle();
      expect(viewModel.state.cart.noteOf(1)!.length, 140);
    });

    testWidgets('el pedido sale con la nota en la línea', (tester) async {
      viewModel.setNote(1, 'sin cebolla');
      await pump(tester);

      await placeOrder(tester);

      final cart =
          verify(
                () => repository.placeOrder(
                  captureAny(),
                  any(),
                  pickupAt: any(named: 'pickupAt'),
                ),
              ).captured.single
              as Cart;
      expect(cart.noteOf(1), 'sin cebolla');
    });

    testWidgets('el resumen de «Pedir de nuevo» se ve y se cierra', (
      tester,
    ) async {
      viewModel.applyReorder(
        [const ReorderItem(product: jugo, cantidad: 1)],
        const ReorderNotice(
          added: 3,
          unavailable: ['Sopa', 'Postre'],
          priceChanged: ['Jugo'],
          adjusted: ['Almuerzo'],
        ),
      );
      await pump(tester);

      expect(find.text('Agregamos 3 productos'), findsOneWidget);
      expect(find.text('No disponibles: Sopa, Postre'), findsOneWidget);
      expect(find.text('Cambió el precio de Jugo'), findsOneWidget);
      expect(find.text('Ajustamos la cantidad de Almuerzo'), findsOneWidget);

      await tester.tap(find.byKey(const Key('cart_reorder_notice_close')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cart_reorder_notice')), findsNothing);
    });

    testWidgets('deshacer al quitar un producto devuelve también su nota', (
      tester,
    ) async {
      viewModel.setNote(1, 'sin cebolla');
      await pump(tester);

      await tester.drag(
        find.byKey(const ValueKey('cart_item_1')),
        const Offset(600, 0),
      );
      await tester.pumpAndSettle();
      expect(viewModel.state.cart.isEmpty, isTrue);
      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();

      expect(viewModel.state.cart.noteOf(1), 'sin cebolla');
    });
  });

  group('selector de hora', () {
    Future<void> open(WidgetTester tester, List<DateTime?> results) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async =>
                    results.add(await showPickupSheet(context, now, null)),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('ofrece Hoy y Mañana, parte 15 min adelante y confirma', (
      tester,
    ) async {
      final results = <DateTime?>[];
      await open(tester, results);

      expect(find.text('Hora de retiro'), findsOneWidget);
      expect(find.text('Hoy'), findsOneWidget);
      expect(find.text('Mañana'), findsOneWidget);
      expect(find.text('Elegir hora: 12:15'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('pickup_time'))).height,
        greaterThanOrEqualTo(48),
      );

      await tester.tap(find.text('Mañana'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pickup_confirm')));
      await tester.pumpAndSettle();

      expect(results.single, DateTime(2026, 12, 9, 12, 15));
    });

    testWidgets('el reloj del sistema cambia la hora', (tester) async {
      final results = <DateTime?>[];
      await open(tester, results);

      await tester.tap(find.byKey(const Key('pickup_time')));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('ACEPTAR'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pickup_confirm')));
      await tester.pumpAndSettle();

      expect(results.single, DateTime(2026, 12, 8, 12, 15));
    });
  });
}
