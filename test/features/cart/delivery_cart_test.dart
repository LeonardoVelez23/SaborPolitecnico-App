import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:sabor_politecnico/features/cart/data/models/delivery_quote_model.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/cart_sync_usecases.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/quote_delivery_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/views/cart_view.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

const _almuerzo = CartProduct(
  id: 1,
  nombre: 'Almuerzo',
  precio: 5,
  stock: 10,
  sucursalId: 1,
);

const _casa = DeliveryAddress(
  id: 10,
  alias: 'Casa',
  calle: 'Av. 10 de Agosto 123',
  referencia: 'Portón azul',
  latitud: -0.8462,
  longitud: -80.1652,
);

const _trabajo = DeliveryAddress(
  id: 20,
  alias: 'Trabajo',
  calle: 'Calle Bolívar 456',
  latitud: -0.8501,
  longitud: -80.1702,
);

DeliveryQuote _quote({
  bool disponible = true,
  DeliveryUnavailableReason? motivo,
  double? distanciaKm = 1.4,
  double costoEnvio = 1.5,
  double minimo = 5,
  int minutosExtra = 15,
  int sucursalId = 1,
  int direccionId = 10,
  double subtotal = 5,
}) => DeliveryQuote(
  disponible: disponible,
  motivo: motivo,
  distanciaKm: distanciaKm,
  costoEnvio: costoEnvio,
  minimo: minimo,
  minutosExtra: minutosExtra,
  sucursalId: sucursalId,
  direccionId: direccionId,
  subtotal: subtotal,
);

class _MockCartRepository extends Mock implements CartRepository {}

class _MockLoad extends Mock implements LoadCartUseCase {}

class _MockSave extends Mock implements SaveCartUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(const Cart());
    registerFallbackValue(OrderMode.domicilio);
  });

  group('DeliveryQuoteModel y CartRemoteDataSource', () {
    test('lee cotización y calcula total y faltante para mínimo', () {
      final available = DeliveryQuoteModel.fromJson(
        {
          'disponible': true,
          'motivo': null,
          'distancia_km': '1.25',
          'costo_envio': '1.50',
          'minimo': '5.00',
          'minutos_extra': 15,
        },
        sucursalId: 1,
        direccionId: 10,
        subtotal: 6.25,
      );
      expect(available.disponible, isTrue);
      expect(available.costoEnvio, 1.5);
      expect(available.total, 7.75);
      expect(available.missingForMinimum, 0);

      final belowMin = DeliveryQuoteModel.fromJson(
        {
          'disponible': false,
          'motivo': 'minimo_no_alcanzado',
          'distancia_km': 0.8,
          'costo_envio': 1.5,
          'minimo': 10,
          'minutos_extra': 15,
        },
        sucursalId: 1,
        direccionId: 10,
        subtotal: 6.5,
      );
      expect(belowMin.motivo, DeliveryUnavailableReason.minimoNoAlcanzado);
      expect(belowMin.missingForMinimum, 3.5);
    });

    test(
      'POST entregas/cotizar envía sucursal_id, direccion_id y subtotal',
      () async {
        final adapter = StubAdapter(
          body: {
            'success': true,
            'data': {
              'disponible': true,
              'motivo': null,
              'distancia_km': 1.2,
              'costo_envio': 1.5,
              'minimo': 5,
              'minutos_extra': 20,
            },
          },
        );
        final ds = CartRemoteDataSourceImpl(apiClientWith(adapter));

        final quote = await ds.quoteDelivery(
          sucursalId: 1,
          direccionId: 10,
          subtotal: 8,
        );

        expect(adapter.lastRequest!.method, 'POST');
        expect(adapter.lastRequest!.path, 'entregas/cotizar');
        expect(adapter.lastRequest!.data, {
          'sucursal_id': 1,
          'direccion_id': 10,
          'subtotal': 8,
        });
        expect(quote.costoEnvio, 1.5);
      },
    );

    test(
      'POST pedidos con domicilio envía direccion_id y nunca hora_retiro',
      () async {
        final adapter = StubAdapter(
          statusCode: 201,
          body: {
            'success': true,
            'data': {'id': 77, 'valor_total': 6.5, 'estado': 'solicitado'},
          },
        );
        final ds = CartRemoteDataSourceImpl(apiClientWith(adapter));

        final placed = await ds.placeOrder(
          const Cart().add(_almuerzo),
          OrderMode.domicilio,
          pickupAt: DateTime(2026, 12, 29, 14),
          direccionId: 10,
        );

        expect(placed, const PlacedOrder(id: 77, total: 6.5));
        expect(adapter.lastRequest!.data, {
          'modalidad': 'domicilio',
          'direccion_id': 10,
          'detalles': [
            {'producto_id': 1, 'cantidad': 1},
          ],
        });
      },
    );
  });

  group('PlaceOrderUseCase (domicilio)', () {
    late _MockCartRepository repo;

    setUp(() {
      repo = _MockCartRepository();
      when(
        () => repo.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
          direccionId: any(named: 'direccionId'),
        ),
      ).thenAnswer((_) async => const Success(PlacedOrder(id: 9, total: 6.5)));
    });

    test(
      'exige dirección, cotización vigente disponible y local sin pausa',
      () async {
        final cart = const Cart().add(_almuerzo);
        final now = DateTime(2026, 12, 29, 12);
        final useCase = PlaceOrderUseCase(repo);

        final noAddress = await useCase(
          cart,
          OrderMode.domicilio,
          pickup: const PickupInfo(hasDelivery: true),
          now: now,
        );
        expect(
          (noAddress as Failed).failure.code,
          MessageCode.deliveryAddressRequired,
        );

        final noQuote = await useCase(
          cart,
          OrderMode.domicilio,
          pickup: const PickupInfo(hasDelivery: true),
          direccionId: 10,
          now: now,
        );
        expect(
          (noQuote as Failed).failure.code,
          MessageCode.deliveryQuoteRequired,
        );

        final staleQuote = await useCase(
          cart,
          OrderMode.domicilio,
          pickup: const PickupInfo(hasDelivery: true),
          direccionId: 10,
          quote: _quote(subtotal: 10),
          now: now,
        );
        expect(
          (staleQuote as Failed).failure.code,
          MessageCode.deliveryQuoteRequired,
        );

        final unavailable = await useCase(
          cart,
          OrderMode.domicilio,
          pickup: const PickupInfo(hasDelivery: true),
          direccionId: 10,
          quote: _quote(
            disponible: false,
            motivo: DeliveryUnavailableReason.fueraDeCobertura,
          ),
          now: now,
        );
        expect(
          (unavailable as Failed).failure.code,
          MessageCode.deliveryUnavailable,
        );

        final paused = await useCase(
          cart,
          OrderMode.domicilio,
          pickup: PickupInfo(
            hasDelivery: true,
            pausedUntil: now.add(const Duration(minutes: 30)),
          ),
          direccionId: 10,
          quote: _quote(),
          now: now,
        );
        expect(
          (paused as Failed).failure.code,
          MessageCode.deliveryBranchPaused,
        );

        verifyNever(
          () => repo.placeOrder(
            any(),
            any(),
            pickupAt: any(named: 'pickupAt'),
            direccionId: any(named: 'direccionId'),
          ),
        );

        final ok = await useCase(
          cart,
          OrderMode.domicilio,
          pickup: const PickupInfo(hasDelivery: true),
          direccionId: 10,
          quote: _quote(),
          now: now,
        );
        expect(ok, const Success(PlacedOrder(id: 9, total: 6.5)));
        verify(
          () => repo.placeOrder(cart, OrderMode.domicilio, direccionId: 10),
        ).called(1);
      },
    );
  });

  group('DeliveryQuoteViewModel (debounce, respuesta vieja, error)', () {
    late _MockCartRepository repo;

    setUp(() => repo = _MockCartRepository());

    test('agrupa cambios seguidos con debounce de 400 ms', () async {
      when(
        () => repo.quoteDelivery(
          sucursalId: any(named: 'sucursalId'),
          direccionId: any(named: 'direccionId'),
          subtotal: any(named: 'subtotal'),
        ),
      ).thenAnswer((inv) async {
        final subtotal = inv.namedArguments[#subtotal] as double;
        return Success(_quote(subtotal: subtotal));
      });

      final vm = DeliveryQuoteViewModel(
        QuoteDeliveryUseCase(repo),
        debounceDelay: const Duration(milliseconds: 80),
      );
      addTearDown(vm.close);

      vm
        ..sync(sucursalId: 1, addressId: 10, subtotal: 5)
        ..sync(sucursalId: 1, addressId: 10, subtotal: 10)
        ..sync(sucursalId: 1, addressId: 10, subtotal: 15);

      // Durante el debounce no se puede pedir y aún no sale ninguna petición.
      expect(vm.state.isLoading, isTrue);
      expect(vm.state.canOrderFor(sucursalId: 1, subtotal: 15), isFalse);
      verifyNever(
        () => repo.quoteDelivery(
          sucursalId: any(named: 'sucursalId'),
          direccionId: any(named: 'direccionId'),
          subtotal: any(named: 'subtotal'),
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 120));

      verify(
        () => repo.quoteDelivery(sucursalId: 1, direccionId: 10, subtotal: 15),
      ).called(1);
      expect(vm.state.canOrderFor(sucursalId: 1, subtotal: 15), isTrue);
    });

    test(
      'descarta una respuesta vieja que llega después de una más nueva',
      () async {
        final first = Completer<Result<DeliveryQuote>>();
        final second = Completer<Result<DeliveryQuote>>();
        var calls = 0;
        when(
          () => repo.quoteDelivery(
            sucursalId: any(named: 'sucursalId'),
            direccionId: any(named: 'direccionId'),
            subtotal: any(named: 'subtotal'),
          ),
        ).thenAnswer((_) => ++calls == 1 ? first.future : second.future);

        final vm = DeliveryQuoteViewModel(
          QuoteDeliveryUseCase(repo),
          debounceDelay: const Duration(milliseconds: 10),
        );
        addTearDown(vm.close);

        vm.sync(sucursalId: 1, addressId: 10, subtotal: 5);
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(calls, 1);

        // El cliente cambia de dirección antes de que responda la primera.
        vm.sync(sucursalId: 1, addressId: 20, subtotal: 5);
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(calls, 2);

        // Responde primero la segunda (la vigente) y luego llega la vieja.
        final quote2 = _quote(direccionId: 20, costoEnvio: 2.5);
        second.complete(Success(quote2));
        await pumpEventQueue();
        expect(vm.state.quote, quote2);

        final quote1 = _quote(direccionId: 10, costoEnvio: 1.0);
        first.complete(Success(quote1));
        await pumpEventQueue();

        // La respuesta vieja se descartó.
        expect(vm.state.quote, quote2);
        expect(vm.state.addressId, 20);
      },
    );

    test('error de red impide pedir y retry vuelve a consultar', () async {
      var attempt = 0;
      when(
        () => repo.quoteDelivery(
          sucursalId: any(named: 'sucursalId'),
          direccionId: any(named: 'direccionId'),
          subtotal: any(named: 'subtotal'),
        ),
      ).thenAnswer((_) async {
        attempt++;
        return attempt == 1
            ? const Failed(NetworkFailure('Sin conexión'))
            : Success(_quote());
      });

      final vm = DeliveryQuoteViewModel(
        QuoteDeliveryUseCase(repo),
        debounceDelay: Duration.zero,
      );
      addTearDown(vm.close);

      vm.sync(sucursalId: 1, addressId: 10, subtotal: 5);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(vm.state.status, DeliveryQuoteStatus.failure);
      expect(vm.state.canOrderFor(sucursalId: 1, subtotal: 5), isFalse);

      vm.retry();
      await pumpEventQueue();

      expect(vm.state.status, DeliveryQuoteStatus.ready);
      expect(vm.state.canOrderFor(sucursalId: 1, subtotal: 5), isTrue);
    });
  });

  group('CartView a domicilio', () {
    late _MockCartRepository repo;
    late CartViewModel cartVm;
    late DeliveryQuoteViewModel quoteVm;

    setUp(() {
      repo = _MockCartRepository();
      final load = _MockLoad();
      final save = _MockSave();
      when(load.call).thenAnswer((_) async => const Success(Cart()));
      when(() => save(any())).thenAnswer((_) async => const Success(null));
      when(
        () => repo.quoteDelivery(
          sucursalId: any(named: 'sucursalId'),
          direccionId: any(named: 'direccionId'),
          subtotal: any(named: 'subtotal'),
        ),
      ).thenAnswer((inv) async {
        final sucursalId = inv.namedArguments[#sucursalId] as int;
        final direccionId = inv.namedArguments[#direccionId] as int;
        final subtotal = inv.namedArguments[#subtotal] as double;
        return Success(
          _quote(
            sucursalId: sucursalId,
            direccionId: direccionId,
            subtotal: subtotal,
          ),
        );
      });
      when(
        () => repo.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
          direccionId: any(named: 'direccionId'),
        ),
      ).thenAnswer((_) async => const Success(PlacedOrder(id: 55, total: 6.5)));
      cartVm = CartViewModel(
        PlaceOrderUseCase(repo),
        load,
        save,
        saveDelay: Duration.zero,
        clock: () => DateTime(2026, 12, 29, 12),
      )..add(_almuerzo);
      quoteVm = DeliveryQuoteViewModel(
        QuoteDeliveryUseCase(repo),
        debounceDelay: Duration.zero,
      );
    });

    tearDown(() async {
      await cartVm.close();
      await quoteVm.close();
    });

    Future<void> pumpCart(
      WidgetTester tester, {
      PickupInfo info = const PickupInfo(hasDelivery: true),
      List<DeliveryAddress> addresses = const [_casa, _trabajo],
      Future<DeliveryAddress?> Function()? onAddAddress,
    }) async {
      tester.view
        ..physicalSize = const Size(800, 2200)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => CartView(
              pickupInfoOf: (_) => info,
              clock: () => DateTime(2026, 12, 29, 12),
              addresses: addresses,
              onAddAddress: onAddAddress,
            ),
          ),
          GoRoute(
            path: '/pedidos/:id',
            builder: (_, state) =>
                Scaffold(body: Text('pedido ${state.pathParameters['id']}')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cartVm),
            BlocProvider.value(value: quoteVm),
          ],
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('«A domicilio» solo aparece si la sucursal tiene envío', (
      tester,
    ) async {
      await pumpCart(tester, info: const PickupInfo(hasDelivery: false));
      expect(find.text('A domicilio'), findsNothing);

      await pumpCart(tester, info: const PickupInfo(hasDelivery: true));
      expect(find.text('A domicilio'), findsOneWidget);
    });

    testWidgets(
      'muestra dirección, Subtotal, Envío, Total, nota de pago y envía pedido',
      (tester) async {
        await pumpCart(tester);

        await tester.tap(find.text('A domicilio'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('cart_pickup')), findsNothing);
        expect(find.text('Casa'), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('cart_subtotal'))).data,
          '\$5.00',
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('cart_delivery_cost'))).data,
          '\$1.50',
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
          '\$6.50',
        );
        expect(
          find.text(
            'Paga con tarjeta antes de que salga tu pedido, o en efectivo al recibirlo.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('cart_place_order')));
        await tester.pumpAndSettle();

        verify(
          () => repo.placeOrder(any(), OrderMode.domicilio, direccionId: 10),
        ).called(1);
        expect(find.text('pedido 55'), findsOneWidget);
      },
    );

    testWidgets(
      'fuera de cobertura y mínimo no alcanzado muestran motivo y deshabilitan pedir',
      (tester) async {
        when(
          () => repo.quoteDelivery(
            sucursalId: any(named: 'sucursalId'),
            direccionId: any(named: 'direccionId'),
            subtotal: any(named: 'subtotal'),
          ),
        ).thenAnswer(
          (_) async => Success(
            _quote(
              disponible: false,
              motivo: DeliveryUnavailableReason.fueraDeCobertura,
              distanciaKm: 7.4,
            ),
          ),
        );
        await pumpCart(tester);
        await tester.tap(find.text('A domicilio'));
        await tester.pumpAndSettle();

        expect(
          find.text('Fuera de cobertura (a 7,4 km de la sucursal).'),
          findsOneWidget,
        );
        expect(
          tester
              .widget<ButtonStyleButton>(
                find.descendant(
                  of: find.byKey(const Key('cart_place_order')),
                  matching: find.byType(FilledButton),
                ),
              )
              .onPressed,
          isNull,
        );

        // Cambiamos a mínimo no alcanzado y cambiamos de dirección.
        when(
          () => repo.quoteDelivery(
            sucursalId: any(named: 'sucursalId'),
            direccionId: any(named: 'direccionId'),
            subtotal: any(named: 'subtotal'),
          ),
        ).thenAnswer(
          (_) async => Success(
            _quote(
              disponible: false,
              motivo: DeliveryUnavailableReason.minimoNoAlcanzado,
              direccionId: 20,
              minimo: 8,
              subtotal: 5,
            ),
          ),
        );
        await tester.tap(find.byKey(const Key('cart_address_selector')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('address_option_20')));
        await tester.pumpAndSettle();

        expect(
          find.text('Te faltan \$3.00 para el mínimo de \$8.00.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'un rechazo con codigo del servidor se muestra y conserva el carrito',
      (tester) async {
        when(
          () => repo.placeOrder(
            any(),
            any(),
            pickupAt: any(named: 'pickupAt'),
            direccionId: any(named: 'direccionId'),
          ),
        ).thenAnswer(
          (_) async => const Failed(
            ServerFailure(
              'Tu dirección está fuera de cobertura',
              statusCode: 400,
              apiCode: 'fuera_de_cobertura',
            ),
          ),
        );
        await pumpCart(tester);
        await tester.tap(find.text('A domicilio'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('cart_place_order')));
        await tester.pumpAndSettle();

        expect(
          find.text('Tu dirección está fuera de cobertura'),
          findsOneWidget,
        );
        expect(cartVm.state.cart.isEmpty, isFalse);
      },
    );

    testWidgets(
      'mover el punto de la dirección elegida vuelve a cotizar; cambiar solo el alias no',
      (tester) async {
        await pumpCart(tester);
        await tester.tap(find.text('A domicilio'));
        await tester.pumpAndSettle();
        final selected = [
          _casa,
          _trabajo,
        ].firstWhere((a) => a.id == quoteVm.state.addressId);
        DeliveryAddress edited({String? alias, double? latitud}) =>
            DeliveryAddress(
              id: selected.id,
              alias: alias ?? selected.alias,
              calle: selected.calle,
              referencia: selected.referencia,
              latitud: latitud ?? selected.latitud,
              longitud: selected.longitud,
            );
        final list = ValueNotifier<List<DeliveryAddress>>([selected]);
        addTearDown(list.dispose);
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: cartVm),
              BlocProvider.value(value: quoteVm),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: appLocales,
              home: ValueListenableBuilder(
                valueListenable: list,
                builder: (_, addresses, _) => CartView(
                  pickupInfoOf: (_) => const PickupInfo(hasDelivery: true),
                  clock: () => DateTime(2026, 12, 29, 12),
                  addresses: addresses,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        clearInteractions(repo);

        list.value = [edited(alias: 'Mi casa')];
        await tester.pumpAndSettle();
        verifyNever(
          () => repo.quoteDelivery(
            sucursalId: any(named: 'sucursalId'),
            direccionId: any(named: 'direccionId'),
            subtotal: any(named: 'subtotal'),
          ),
        );

        list.value = [edited(latitud: selected.latitud + 0.05)];
        await tester.pumpAndSettle();
        verify(
          () => repo.quoteDelivery(
            sucursalId: any(named: 'sucursalId'),
            direccionId: selected.id,
            subtotal: any(named: 'subtotal'),
          ),
        ).called(1);
      },
    );

    testWidgets('con la sucursal pausada avisa y no envía al servidor', (
      tester,
    ) async {
      final now = DateTime(2026, 12, 29, 12);
      await pumpCart(
        tester,
        info: PickupInfo(
          hasDelivery: true,
          pausedUntil: now.add(const Duration(minutes: 45)),
        ),
      );
      await tester.tap(find.text('A domicilio'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cart_delivery_paused')), findsOneWidget);

      await tester.tap(find.byKey(const Key('cart_place_order')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'El local pausó los pedidos por ahora. Intenta cuando reanude.',
        ),
        findsOneWidget,
      );
      verifyNever(
        () => repo.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
          direccionId: any(named: 'direccionId'),
        ),
      );
    });
  });
}
