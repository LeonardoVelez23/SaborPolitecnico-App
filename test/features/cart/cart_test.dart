import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:sabor_politecnico/features/cart/data/models/cart_model.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/cart_sync_usecases.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/views/cart_view.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/add_to_cart_button.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

const almuerzo = CartProduct(id: 1, nombre: 'Almuerzo', precio: 2.5, stock: 10);
const jugo = CartProduct(id: 2, nombre: 'Jugo', precio: 1, stock: 3);
const sopa = CartProduct(id: 3, nombre: 'Sopa', precio: 2, stock: 80);

class _MockRepository extends Mock implements CartRepository {}

class _MockPlaceOrder extends Mock implements PlaceOrderUseCase {}

class _MockLoadCart extends Mock implements LoadCartUseCase {}

class _MockSaveCart extends Mock implements SaveCartUseCase {}

/// Uso de casos de sincronización que no hacen nada (carrito vacío guardado).
(_MockLoadCart, _MockSaveCart) _syncFakes() {
  final load = _MockLoadCart();
  final save = _MockSaveCart();
  when(load.call).thenAnswer((_) async => const Success(Cart()));
  when(() => save(any())).thenAnswer((_) async => const Success(null));
  return (load, save);
}

Map<String, Object?> _itemJson(
  int id,
  int cantidad, {
  int stock = 10,
  String estado = 'disponible',
}) => {
  'producto_id': id,
  'cantidad': cantidad,
  'producto': {
    'id': id,
    'nombre': 'Producto $id',
    'precio': 2.5,
    'cantidad_disponible': stock,
    'estado': estado,
    'imagen_codigo': null,
  },
};

void main() {
  setUpAll(() {
    registerFallbackValue(const Cart());
    registerFallbackValue(OrderMode.enLinea);
    registerFallbackValue(const PickupInfo());
  });

  group('Cart', () {
    test('agrega, suma unidades y calcula el total (CA-11)', () {
      final cart = const Cart().add(almuerzo).add(almuerzo).add(jugo);

      expect(cart.quantityOf(almuerzo.id), 2);
      expect(cart.unidades, 3);
      expect(cart.total, 6.0);
    });

    test('no pasa del stock ni de 50 unidades (RN-06)', () {
      expect(const Cart().setQuantity(jugo, 5).quantityOf(jugo.id), 3);
      expect(const Cart().setQuantity(sopa, 51).quantityOf(sopa.id), 50);
      expect(const Cart().add(jugo).add(jugo).add(jugo).add(jugo).unidades, 3);
    });

    test(
      'es de una sola sucursal: un producto de otra lo reinicia (RF-39)',
      () {
        const deA = CartProduct(
          id: 10,
          nombre: 'A',
          precio: 1,
          stock: 5,
          sucursalId: 1,
        );
        const otroDeA = CartProduct(
          id: 11,
          nombre: 'A2',
          precio: 1,
          stock: 5,
          sucursalId: 1,
        );
        const deB = CartProduct(
          id: 20,
          nombre: 'B',
          precio: 1,
          stock: 5,
          sucursalId: 2,
        );
        final cart = const Cart().add(deA).add(otroDeA);
        expect(cart.sucursalId, 1);
        expect(cart.isFromOtherBranch(deB), isTrue);
        expect(cart.isFromOtherBranch(otroDeA), isFalse);

        final nuevo = cart.add(deB);
        expect(nuevo.items.map((i) => i.product.id), [20]);
        expect(nuevo.sucursalId, 2);
        // Lo guardado de otra sucursal no se mezcla con lo local.
        expect(cart.mergedWith(const Cart().add(deB)), cart);
        expect(const Cart().mergedWith(cart), cart);
      },
    );

    test('lee la sucursal de cada producto guardado', () {
      final json = _itemJson(1, 2);
      (json['producto']! as Map<String, Object?>)['sucursal_id'] = 4;
      expect(
        CartModel.fromJson({
          'items': [json],
        }).sucursalId,
        4,
      );
    });

    test('lee imagen_url del carrito y tolera cuando no viene', () {
      const url = 'https://cdn.example.com/productos/p1.webp';
      final conUrl = _itemJson(1, 1);
      (conUrl['producto']! as Map<String, Object?>)['imagen_url'] = url;
      final sinUrl = _itemJson(2, 1);

      final cart = CartModel.fromJson({
        'items': [conUrl, sinUrl],
      });
      expect(cart.items[0].product.imageUrl, url);
      expect(cart.items[1].product.imageUrl, isNull);
    });

    test('cantidad 0 o quitar lo saca del carrito', () {
      final cart = const Cart().add(almuerzo).add(jugo);

      expect(cart.setQuantity(almuerzo, 0).quantityOf(almuerzo.id), 0);
      expect(cart.remove(jugo.id).items.single.product, almuerzo);
    });
  });

  group('crear pedido', () {
    test('no envía un carrito vacío', () async {
      final repository = _MockRepository();

      final result = await PlaceOrderUseCase(repository)(
        const Cart(),
        OrderMode.enLinea,
      );

      expect((result as Failed).failure.code, MessageCode.cartEmpty);
      verifyNever(
        () => repository.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
        ),
      );
    });

    test(
      'POST /pedidos con modalidad y detalles; lee número y total',
      () async {
        final adapter = StubAdapter(
          statusCode: 201,
          body: {
            'success': true,
            'data': {'id': 42, 'valor_total': 6, 'estado': 'solicitado'},
          },
        );

        final order = await CartRemoteDataSourceImpl(apiClientWith(adapter))
            .placeOrder(
              const Cart().add(almuerzo).add(almuerzo).add(jugo),
              OrderMode.presencial,
            );

        expect(order, const PlacedOrder(id: 42, total: 6));
        expect(adapter.lastRequest!.method, 'POST');
        expect(adapter.lastRequest!.path, 'pedidos');
        expect(adapter.lastRequest!.data, {
          'modalidad': 'presencial',
          'detalles': [
            {'producto_id': 1, 'cantidad': 2},
            {'producto_id': 2, 'cantidad': 1},
          ],
        });
      },
    );
  });

  group('CartViewModel', () {
    late _MockPlaceOrder placeOrder;
    late _MockLoadCart loadCart;
    late _MockSaveCart saveCart;

    setUp(() {
      placeOrder = _MockPlaceOrder();
      (loadCart, saveCart) = _syncFakes();
    });

    CartViewModel build() => CartViewModel(
      placeOrder,
      loadCart,
      saveCart,
      saveDelay: const Duration(milliseconds: 1),
      retryDelay: const Duration(milliseconds: 1),
    );

    blocTest<CartViewModel, CartState>(
      'al enviar con éxito vacía el carrito y guarda el pedido',
      setUp: () => when(
        () => placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
          pickup: any(named: 'pickup'),
          now: any(named: 'now'),
        ),
      ).thenAnswer((_) async => const Success(PlacedOrder(id: 42, total: 2.5))),
      build: build,
      seed: () => CartState(cart: const Cart().add(almuerzo)),
      act: (vm) => vm.placeOrder(),
      expect: () => [
        CartState(
          cart: const Cart().add(almuerzo),
          status: CartStatus.submitting,
        ),
        const CartState(
          status: CartStatus.placed,
          placedOrder: PlacedOrder(id: 42, total: 2.5),
        ),
      ],
    );

    blocTest<CartViewModel, CartState>(
      'si el servidor rechaza, conserva el carrito y muestra el error',
      setUp: () =>
          when(
            () => placeOrder(
              any(),
              any(),
              pickupAt: any(named: 'pickupAt'),
              pickup: any(named: 'pickup'),
              now: any(named: 'now'),
            ),
          ).thenAnswer(
            (_) async => const Failed(ServerFailure('Stock insuficiente')),
          ),
      build: build,
      seed: () => CartState(cart: const Cart().add(almuerzo)),
      act: (vm) => vm.placeOrder(),
      skip: 1,
      expect: () => [
        CartState(
          cart: const Cart().add(almuerzo),
          status: CartStatus.failure,
          error: const ServerFailure('Stock insuficiente'),
        ),
      ],
    );

    blocTest<CartViewModel, CartState>(
      'editar limpia el error anterior',
      build: build,
      seed: () => const CartState(
        status: CartStatus.failure,
        error: ServerFailure('x'),
      ),
      act: (vm) => vm.add(jugo),
      expect: () => [CartState(cart: const Cart().add(jugo))],
    );
  });

  group('carrito en el servidor', () {
    late _MockPlaceOrder placeOrder;
    late _MockLoadCart loadCart;
    late _MockSaveCart saveCart;

    setUp(() {
      placeOrder = _MockPlaceOrder();
      (loadCart, saveCart) = _syncFakes();
    });

    CartViewModel build() => CartViewModel(
      placeOrder,
      loadCart,
      saveCart,
      saveDelay: const Duration(milliseconds: 1),
      retryDelay: const Duration(milliseconds: 1),
    );

    Future<void> waitSync() =>
        Future<void>.delayed(const Duration(milliseconds: 30));

    test('lee el carrito con el stock vigente y descarta lo no disponible', () {
      final cart = CartModel.fromJson({
        'items': [
          _itemJson(1, 3),
          _itemJson(2, 8, stock: 5),
          _itemJson(3, 1, estado: 'no disponible'),
          _itemJson(4, 2, stock: 0),
        ],
      });

      expect(cart.items.map((i) => (i.product.id, i.cantidad)), [
        (1, 3),
        (2, 5),
      ]);
      expect(cart.items.first.product.precio, 2.5);
      expect(CartModel.toJson(cart), {
        'items': [
          {'producto_id': 1, 'cantidad': 3},
          {'producto_id': 2, 'cantidad': 5},
        ],
      });
    });

    test('GET y PUT carrito', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': {
            'items': [_itemJson(1, 2)],
          },
        },
      );
      final remote = CartRemoteDataSourceImpl(apiClientWith(adapter));

      expect((await remote.getCart()).unidades, 2);
      expect(adapter.lastRequest!.method, 'GET');
      expect(adapter.lastRequest!.path, 'carrito');

      await remote.saveCart(const Cart().add(jugo));
      expect(adapter.lastRequest!.method, 'PUT');
      expect(adapter.lastRequest!.path, 'carrito');
      expect(adapter.lastRequest!.data, {
        'items': [
          {'producto_id': 2, 'cantidad': 1},
        ],
      });
    });

    test(
      'al abrir recupera el carrito guardado sin volver a guardarlo',
      () async {
        when(
          loadCart.call,
        ).thenAnswer((_) async => Success(const Cart().add(almuerzo)));
        final vm = build();
        addTearDown(vm.close);

        final loading = vm.load();
        expect(vm.state.loading, isTrue);
        await loading;
        await waitSync();

        expect(vm.state.loading, isFalse);
        expect(vm.state.cart.quantityOf(almuerzo.id), 1);
        verifyNever(() => saveCart(any()));
      },
    );

    test('guarda una sola vez tras varios cambios seguidos', () async {
      final vm = build();
      addTearDown(vm.close);
      await vm.load();

      vm
        ..add(almuerzo)
        ..add(almuerzo)
        ..add(jugo);
      await waitSync();

      final guardado = verify(() => saveCart(captureAny())).captured;
      expect(guardado, hasLength(1));
      expect((guardado.single as Cart).unidades, 3);
    });

    test(
      'lo agregado antes de terminar la carga se combina con lo guardado',
      () async {
        final guardado = Completer<Result<Cart>>();
        when(loadCart.call).thenAnswer((_) => guardado.future);
        final vm = build();
        addTearDown(vm.close);

        final loading = vm.load();
        vm.add(jugo);
        guardado.complete(
          Success(const Cart().add(almuerzo).add(jugo).add(jugo)),
        );
        await loading;
        await waitSync();

        expect(vm.state.cart.quantityOf(jugo.id), 1);
        expect(vm.state.cart.quantityOf(almuerzo.id), 1);
        final enviado =
            verify(() => saveCart(captureAny())).captured.last as Cart;
        expect(enviado.unidades, 2);
      },
    );

    test(
      'si no pudo leerlo, lo lee antes de guardar para no borrarlo',
      () async {
        when(
          loadCart.call,
        ).thenAnswer((_) async => const Failed(NetworkFailure('sin conexión')));
        final vm = build();
        addTearDown(vm.close);
        await vm.load();
        expect(vm.state.loading, isFalse);

        when(
          loadCart.call,
        ).thenAnswer((_) async => Success(const Cart().add(almuerzo)));
        vm.add(jugo);
        await waitSync();

        final enviado =
            verify(() => saveCart(captureAny())).captured.last as Cart;
        expect(enviado.quantityOf(almuerzo.id), 1);
        expect(enviado.quantityOf(jugo.id), 1);
      },
    );

    test('si guardar falla, reintenta', () async {
      var intentos = 0;
      when(() => saveCart(any())).thenAnswer((_) async {
        intentos++;
        return intentos == 1
            ? const Failed(NetworkFailure('sin conexión'))
            : const Success(null);
      });
      final vm = build();
      addTearDown(vm.close);
      await vm.load();

      vm.add(jugo);
      await waitSync();

      expect(intentos, 2);
    });

    test(
      'el pedido espera al guardado en curso y después no guarda más',
      () async {
        final guardando = Completer<Result<void>>();
        final orden = <String>[];
        when(() => saveCart(any())).thenAnswer((_) {
          orden.add('guardar');
          return guardando.future;
        });
        when(
          () => placeOrder(
            any(),
            any(),
            pickupAt: any(named: 'pickupAt'),
            pickup: any(named: 'pickup'),
            now: any(named: 'now'),
          ),
        ).thenAnswer((_) async {
          orden.add('pedido');
          return const Success(PlacedOrder(id: 7, total: 2.5));
        });
        final vm = build();
        addTearDown(vm.close);
        await vm.load();

        vm.add(almuerzo);
        await waitSync();
        final enviando = vm.placeOrder();
        await waitSync();
        expect(orden, ['guardar']);

        guardando.complete(const Success(null));
        await enviando;
        await waitSync();

        expect(orden, ['guardar', 'pedido']);
        expect(vm.state.cart.isEmpty, isTrue);
      },
    );
  });

  group('vistas', () {
    late _MockPlaceOrder placeOrder;
    late CartViewModel viewModel;

    setUp(() {
      placeOrder = _MockPlaceOrder();
      final (load, save) = _syncFakes();
      viewModel = CartViewModel(
        placeOrder,
        load,
        save,
        saveDelay: Duration.zero,
      );
    });

    tearDown(() => viewModel.close());

    Widget app(Widget child) => BlocProvider.value(
      value: viewModel,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        home: Scaffold(body: child),
      ),
    );

    testWidgets('Agregar muestra la cantidad y el + se apaga en el tope', (
      tester,
    ) async {
      await tester.pumpWidget(app(const AddToCartButton(product: jugo)));

      await tester.tap(find.text('Agregar'));
      await tester.pump();
      expect(viewModel.state.cart.quantityOf(jugo.id), 1);

      await tester.tap(find.byKey(const Key('cart_increase')));
      await tester.tap(find.byKey(const Key('cart_increase')));
      await tester.pump();

      expect(find.text('3'), findsOneWidget);
      final plus = tester.widget<IconButton>(
        find.byKey(const Key('cart_increase')),
      );
      expect(plus.onPressed, isNull);
      // Deja correr el guardado en el servidor.
      await tester.pump(const Duration(milliseconds: 1));
    });

    testWidgets('menú: papelera separada quita todo; − resta de a una', (
      tester,
    ) async {
      viewModel.setQuantity(almuerzo, 5);
      await tester.pumpWidget(app(const AddToCartButton(product: almuerzo)));

      await tester.tap(find.byKey(const Key('cart_decrease')));
      await tester.pump();
      expect(viewModel.state.cart.quantityOf(almuerzo.id), 4);

      await tester.tap(find.byKey(const Key('cart_remove')));
      await tester.pump();
      expect(viewModel.state.cart.quantityOf(almuerzo.id), 0);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Se quitó Almuerzo del carrito'), findsOneWidget);

      // «Deshacer» devuelve lo que había.
      await tester.tap(find.text('Deshacer'));
      await tester.pump();
      expect(viewModel.state.cart.quantityOf(almuerzo.id), 4);
      await tester.pump(const Duration(milliseconds: 1));
    });

    testWidgets('«Deshacer» funciona antes de los 3 s', (tester) async {
      viewModel.setQuantity(almuerzo, 5);
      await tester.pumpWidget(app(const AddToCartButton(product: almuerzo)));
      await tester.tap(find.byKey(const Key('cart_remove')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Se quitó Almuerzo del carrito'), findsOneWidget);

      await tester.tap(find.text('Deshacer'));
      await tester.pump();
      expect(viewModel.state.cart.quantityOf(almuerzo.id), 5);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('el aviso con acción se cierra solo tras 3 s', (tester) async {
      viewModel.setQuantity(almuerzo, 5);
      await tester.pumpWidget(app(const AddToCartButton(product: almuerzo)));
      await tester.tap(find.byKey(const Key('cart_remove')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Deshacer'), findsOneWidget);

      await tester.pump(AppSnackBar.displayDuration);
      // El temporizador nace al terminar la entrada; luego corre la salida.
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Se quitó Almuerzo del carrito'), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
    });

    testWidgets('menú: con 1 unidad − quita el producto; + respeta el tope', (
      tester,
    ) async {
      viewModel.add(jugo);
      await tester.pumpWidget(app(const AddToCartButton(product: jugo)));

      // La papelera sigue ahí aunque haya una unidad y − es un «−».
      expect(find.byKey(const Key('cart_remove')), findsOneWidget);
      expect(find.byIcon(Icons.remove), findsOneWidget);

      viewModel.setQuantity(jugo, 3); // stock 3
      await tester.pump();
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('cart_increase')))
            .onPressed,
        isNull,
      );

      viewModel.setQuantity(jugo, 1);
      await tester.pump();
      await tester.tap(find.byKey(const Key('cart_decrease')));
      await tester.pump();
      expect(viewModel.state.cart.quantityOf(jugo.id), 0);
      await tester.pump(const Duration(milliseconds: 1));
    });

    for (final (width, scale) in [
      (150.0, 1.0),
      (170.0, 1.2),
      (170.0, 1.29),
      (360.0, 1.0),
    ]) {
      testWidgets('controles ≥ 48 dp y sin desbordes ($width dp, ×$scale)', (
        tester,
      ) async {
        viewModel.setQuantity(almuerzo, 12);
        await tester.pumpWidget(
          BlocProvider.value(
            value: viewModel,
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: appLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    child: const AddToCartButton(product: almuerzo),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        for (final key in ['cart_remove', 'cart_decrease', 'cart_increase']) {
          final size = tester.getSize(find.byKey(Key(key)));
          expect(size.width, greaterThanOrEqualTo(48), reason: key);
          expect(size.height, greaterThanOrEqualTo(48), reason: key);
        }
        await tester.pump(const Duration(milliseconds: 1));
      });
    }

    testWidgets('carrito: papelera quita la línea; − resta; con 1, − quita', (
      tester,
    ) async {
      viewModel
        ..setQuantity(almuerzo, 5)
        ..add(jugo);
      await tester.pumpWidget(app(const CartView()));

      final almuerzoTile = find.byKey(ValueKey('cart_item_${almuerzo.id}'));
      final jugoTile = find.byKey(ValueKey('cart_item_${jugo.id}'));
      Finder inTile(Finder tile, String key) =>
          find.descendant(of: tile, matching: find.byKey(Key(key)));

      await tester.tap(inTile(almuerzoTile, 'cart_decrease'));
      await tester.pump();
      expect(viewModel.state.cart.quantityOf(almuerzo.id), 4);

      await tester.tap(inTile(almuerzoTile, 'cart_remove'));
      await tester.pumpAndSettle();
      expect(viewModel.state.cart.quantityOf(almuerzo.id), 0);
      expect(almuerzoTile, findsNothing);

      // Con 1 unidad, − deja 0 y quita la línea.
      await tester.tap(inTile(jugoTile, 'cart_decrease'));
      await tester.pumpAndSettle();
      expect(viewModel.state.cart.isEmpty, isTrue);
    });

    testWidgets('con la sucursal cerrada no deja agregar (UX-15)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(const AddToCartButton(product: jugo, closed: true)),
      );

      expect(find.text('Agregar'), findsNothing);
      expect(find.text('Cerrado'), findsOneWidget);
      final button = tester.widget<ButtonStyleButton>(
        find.byKey(Key('add_to_cart_${jugo.id}')),
      );
      expect(button.onPressed, isNull);
      final node = tester.getSemantics(
        find.byKey(Key('add_to_cart_${jugo.id}')),
      );
      expect(node.label, contains('Cerrado'));
      expect(
        find.byTooltip('La sucursal está cerrada; no recibe pedidos ahora.'),
        findsOneWidget,
      );
      expect(viewModel.state.cart.quantityOf(jugo.id), 0);
      semantics.dispose();
    });

    testWidgets('el carrito muestra el total y envía el pedido', (
      tester,
    ) async {
      when(
        () => placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
          pickup: any(named: 'pickup'),
          now: any(named: 'now'),
        ),
      ).thenAnswer(
        (_) async => const Failed(ServerFailure('Stock insuficiente')),
      );
      viewModel
        ..add(almuerzo)
        ..add(almuerzo)
        ..add(jugo);
      await tester.pumpWidget(app(const CartView()));

      expect(find.text('\$6.00'), findsOneWidget);
      expect(find.text('Almuerzo'), findsOneWidget);

      await tester.tap(find.text('Consumir aquí'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('cart_place_order')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cart_place_order')));
      await tester.pumpAndSettle();

      final enviado = verify(
        () => placeOrder(
          captureAny(),
          captureAny(),
          pickupAt: any(named: 'pickupAt'),
          pickup: any(named: 'pickup'),
          now: any(named: 'now'),
        ),
      ).captured;
      expect((enviado[0] as Cart).unidades, 3);
      expect(enviado[1], OrderMode.presencial);
      expect(find.text('Stock insuficiente'), findsOneWidget);
    });

    testWidgets(
      'deslizar a la derecha elimina el producto completo y permite deshacer',
      (tester) async {
        viewModel
          ..setQuantity(almuerzo, 5)
          ..add(jugo);
        await tester.pumpWidget(app(const CartView()));

        expect(find.text('\$13.50'), findsOneWidget);

        // Deslizar a la izquierda no elimina.
        await tester.drag(
          find.byKey(ValueKey('cart_item_${almuerzo.id}')),
          const Offset(-500, 0),
        );
        await tester.pumpAndSettle();
        expect(viewModel.state.cart.quantityOf(almuerzo.id), 5);

        // Deslizar de izquierda a derecha quita las 5 unidades de golpe.
        await tester.drag(
          find.byKey(ValueKey('cart_item_${almuerzo.id}')),
          const Offset(500, 0),
        );
        await tester.pumpAndSettle();

        expect(viewModel.state.cart.quantityOf(almuerzo.id), 0);
        expect(find.text('Almuerzo'), findsNothing);
        expect(find.text('\$1.00'), findsOneWidget);
        expect(find.text('Se quitó Almuerzo del carrito'), findsOneWidget);

        // «Deshacer» devuelve el producto con su cantidad original (5).
        await tester.tap(find.text('Deshacer'));
        await tester.pumpAndSettle();

        expect(viewModel.state.cart.quantityOf(almuerzo.id), 5);
        expect(find.text('Almuerzo'), findsOneWidget);
        expect(find.text('\$13.50'), findsOneWidget);
      },
    );
  });
}
