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
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/views/cart_view.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/add_to_cart_button.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

const almuerzo = CartProduct(id: 1, nombre: 'Almuerzo', precio: 2.5, stock: 10);
const jugo = CartProduct(id: 2, nombre: 'Jugo', precio: 1, stock: 3);
const sopa = CartProduct(id: 3, nombre: 'Sopa', precio: 2, stock: 80);

class _MockRepository extends Mock implements CartRepository {}

class _MockPlaceOrder extends Mock implements PlaceOrderUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(const Cart());
    registerFallbackValue(OrderMode.enLinea);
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
      verifyNever(() => repository.placeOrder(any(), any()));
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

    setUp(() => placeOrder = _MockPlaceOrder());

    blocTest<CartViewModel, CartState>(
      'al enviar con éxito vacía el carrito y guarda el pedido',
      setUp: () => when(
        () => placeOrder(any(), any()),
      ).thenAnswer((_) async => const Success(PlacedOrder(id: 42, total: 2.5))),
      build: () => CartViewModel(placeOrder),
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
      setUp: () => when(() => placeOrder(any(), any())).thenAnswer(
        (_) async => const Failed(ServerFailure('Stock insuficiente')),
      ),
      build: () => CartViewModel(placeOrder),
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
      build: () => CartViewModel(placeOrder),
      seed: () => const CartState(
        status: CartStatus.failure,
        error: ServerFailure('x'),
      ),
      act: (vm) => vm.add(jugo),
      expect: () => [CartState(cart: const Cart().add(jugo))],
    );
  });

  group('vistas', () {
    late _MockPlaceOrder placeOrder;
    late CartViewModel viewModel;

    setUp(() {
      placeOrder = _MockPlaceOrder();
      viewModel = CartViewModel(placeOrder);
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
    });

    testWidgets('el carrito muestra el total y envía el pedido', (
      tester,
    ) async {
      when(() => placeOrder(any(), any())).thenAnswer(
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
      await tester.tap(find.byKey(const Key('cart_place_order')));
      await tester.pumpAndSettle();

      final enviado = verify(
        () => placeOrder(captureAny(), captureAny()),
      ).captured;
      expect((enviado[0] as Cart).unidades, 3);
      expect(enviado[1], OrderMode.presencial);
      expect(find.text('Stock insuficiente'), findsOneWidget);
    });
  });
}
