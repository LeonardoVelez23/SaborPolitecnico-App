import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/repositories/orders_repository.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_orders_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/start_card_payment_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/order_rating_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/orders_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/payment_result_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/payment_page.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

/// Un pedido como lo devuelve `GET /pedidos/mios`.
Map<String, dynamic> pedidoJson({
  int id = 42,
  String estado = 'solicitado',
  Map<String, dynamic>? pago,
  int? sucursalId,
}) => {
  'id': id,
  if (sucursalId != null)
    'sucursal': {
      'id': sucursalId,
      'nombre': 'Principal',
      'restaurante': {'id': 1, 'nombre': 'Sabor Politécnico'},
    },
  'fecha': '2026-11-13',
  'hora': '12:05:00',
  'modalidad': 'en línea',
  'estado': estado,
  'valor_total': 6,
  'cliente_id': 3,
  'detalles': [
    {
      'id': 1,
      'cantidad': 2,
      'precio_unitario': 2.5,
      'subtotal': 5,
      'producto': {
        'id': 1,
        'codigo': 'ALM',
        'nombre': 'Almuerzo',
        'precio': 2.5,
        'imagen_codigo': 'almuerzo',
      },
    },
    {
      'id': 2,
      'cantidad': 1,
      'precio_unitario': 1,
      'subtotal': 1,
      'producto': {'id': 2, 'nombre': 'Jugo', 'imagen_codigo': null},
    },
  ],
  'pago': pago,
};

Order pedido({
  int id = 42,
  String estado = 'solicitado',
  Map<String, dynamic>? pago,
  int? sucursalId,
}) => OrderModel.fromJson(
  pedidoJson(id: id, estado: estado, pago: pago, sucursalId: sucursalId),
);

class _MockRepository extends Mock implements OrdersRepository {}

class _MockGetMyOrders extends Mock implements GetMyOrdersUseCase {}

class _MockStartPayment extends Mock implements StartCardPaymentUseCase {}

void main() {
  group('datos', () {
    test('lee el pedido con sus productos y su pago', () {
      final order = pedido(
        estado: 'en preparación',
        pago: {
          'id': 9,
          'fecha': '2026-11-13',
          'valor': 6,
          'metodo_pago': 'tarjeta',
          'estado': 'pendiente',
        },
      );

      expect(order.estado, OrderStatus.enPreparacion);
      expect(order.modalidad, OrderModality.enLinea);
      expect(order.createdAt, DateTime(2026, 11, 13, 12, 5));
      expect(order.total, 6);
      expect(order.unidades, 3);
      expect(order.lines.first.nombre, 'Almuerzo');
      expect(order.lines.first.imagenCodigo, 'almuerzo');
      expect(order.lines.first.imageUrl, isNull);
      expect(
        order.payment,
        Payment(
          valor: 6,
          metodo: PaymentMethod.tarjeta,
          estado: PaymentStatus.pendiente,
          fecha: DateTime(2026, 11, 13),
        ),
      );
    });

    test('lee imagen_url en las líneas del pedido y tolera valores nulos', () {
      const url = 'https://cdn.example.com/productos/almuerzo.jpg';
      final json = pedidoJson();
      final detalles = json['detalles'] as List<dynamic>;
      final primero =
          (detalles[0] as Map<String, dynamic>)['producto']
              as Map<String, dynamic>;
      primero['imagen_url'] = url;
      final segundo =
          (detalles[1] as Map<String, dynamic>)['producto']
              as Map<String, dynamic>;
      segundo['imagen_url'] = '   ';

      final order = OrderModel.fromJson(json);
      expect(order.lines[0].imageUrl, url);
      expect(order.lines[1].imageUrl, isNull);
    });

    test('un estado o modalidad desconocidos no rompen la lectura', () {
      final json = pedidoJson(estado: 'otro')..['modalidad'] = 'dron';
      final order = OrderModel.fromJson(json);
      expect(order.estado, OrderStatus.desconocido);
      expect(order.estadoRaw, 'otro');
      expect(order.modalidad, OrderModality.desconocida);
      expect(order.modalidadRaw, 'dron');
    });

    test('consulta GET pedidos/mios', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': [pedidoJson()],
        },
      );

      final orders = await OrdersRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).getMyOrders();

      expect(adapter.lastRequest!.path, 'pedidos/mios');
      expect(orders.single.id, 42);
    });

    test('los pedidos en curso van primero', () async {
      final repository = _MockRepository();
      when(repository.getMyOrders).thenAnswer(
        (_) async => Success([
          pedido(id: 3, estado: 'entregado'),
          pedido(id: 2, estado: 'listo'),
          pedido(id: 1, estado: 'solicitado'),
          pedido(id: 4, estado: 'cancelado'),
        ]),
      );

      final result = await GetMyOrdersUseCase(repository)();

      expect((result as Success<List<Order>>).value.map((o) => o.id), [
        2,
        1,
        4,
        3,
      ]);
    });
  });

  group('pago con tarjeta (RF-22)', () {
    test('POST pagos/payphone/preparar devuelve la página de pago', () async {
      final adapter = StubAdapter(
        statusCode: 201,
        body: {
          'success': true,
          'data': {
            'url': 'https://pay.payphonetodoesposible.com/PayWithCard/x',
            'client_transaction_id': 'SP42-abc',
          },
        },
      );

      final url = await OrdersRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).startCardPayment(42);

      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, 'pagos/payphone/preparar');
      expect(adapter.lastRequest!.data, {'pedido_id': 42});
      expect(
        url,
        Uri.parse('https://pay.payphonetodoesposible.com/PayWithCard/x'),
      );
    });

    test('rechaza una página de pago que no sea https', () {
      final adapter = StubAdapter(
        statusCode: 201,
        body: {
          'success': true,
          'data': {'url': 'http://otro.sitio/pago'},
        },
      );

      expect(
        () => OrdersRemoteDataSourceImpl(
          apiClientWith(adapter),
        ).startCardPayment(42),
        throwsA(isA<ServerException>()),
      );
    });

    test(
      'se paga desde que se hace el pedido, salvo cancelado o ya pagado',
      () {
        Map<String, dynamic> pago(String estado) => {
          'valor': 6,
          'metodo_pago': 'efectivo',
          'estado': estado,
        };

        expect(pedido().canPayByCard, isTrue);
        expect(pedido(pago: pago('pendiente')).canPayByCard, isTrue);
        expect(pedido(estado: 'cancelado').canPayByCard, isFalse);
        expect(pedido(pago: pago('aprobado')).canPayByCard, isFalse);
        expect(pedido(pago: pago('reembolsado')).canPayByCard, isFalse);
      },
    );

    testWidgets('al volver de Payphone cierra la página y recarga', (
      tester,
    ) async {
      var closed = 0;
      var reloaded = 0;
      await tester.pumpWidget(
        PaymentReturnListener(
          closePage: () async => closed++,
          onReturn: () => reloaded++,
          child: const SizedBox(),
        ),
      );
      final observer =
          tester.state(find.byType(PaymentReturnListener))
              as WidgetsBindingObserver;

      final handled = await observer.didPushRouteInformation(
        RouteInformation(uri: Uri.parse('/pedidos/42')),
      );
      await observer.didPushRouteInformation(
        RouteInformation(uri: Uri.parse('/menu')),
      );

      expect(handled, isFalse); // el router abre el pedido
      expect(closed, 1);
      expect(reloaded, 1);
    });

    testWidgets('al volver a primer plano tras salir avisa una sola vez', (
      tester,
    ) async {
      var resumed = 0;
      await tester.pumpWidget(
        PaymentReturnListener(
          closePage: () async {},
          onReturn: () {},
          onResume: () => resumed++,
          child: const SizedBox(),
        ),
      );
      final observer =
          tester.state(find.byType(PaymentReturnListener))
              as WidgetsBindingObserver;

      observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(resumed, 0); // nunca salió de la app

      observer
        ..didChangeAppLifecycleState(AppLifecycleState.inactive)
        ..didChangeAppLifecycleState(AppLifecycleState.hidden)
        ..didChangeAppLifecycleState(AppLifecycleState.paused)
        ..didChangeAppLifecycleState(AppLifecycleState.resumed)
        ..didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(resumed, 1);
    });

    test('el pago esperado se entrega una sola vez', () {
      final viewModel = OrdersViewModel(_MockGetMyOrders(), _MockStartPayment())
        ..awaitPaymentReturn(42);
      addTearDown(viewModel.close);

      expect(viewModel.takeAwaitedPayment(), 42);
      expect(viewModel.takeAwaitedPayment(), isNull);
    });

    test('lee la referencia y la fecha del pago', () {
      final order = pedido(
        pago: {
          'fecha': '2026-11-16T17:03:40.750Z',
          'valor': 6,
          'metodo_pago': 'tarjeta',
          'numero_referencia': 'Payphone 123',
          'estado': 'aprobado',
        },
      );

      expect(order.payment?.referencia, 'Payphone 123');
      expect(
        order.payment?.fecha?.isAtSameMomentAs(
          DateTime.utc(2026, 11, 16, 17, 3, 40, 750),
        ),
        isTrue,
      );
      expect(
        pedido(
          pago: {'valor': 6, 'metodo_pago': 'efectivo', 'estado': 'aprobado'},
        ).payment?.referencia,
        isNull,
      );
    });
  });

  group('actualización en vivo (RF-27)', () {
    late _MockGetMyOrders getMyOrders;

    setUp(() => getMyOrders = _MockGetMyOrders());

    testWidgets('consulta cada 3 s mientras haya pedidos en curso', (
      tester,
    ) async {
      var responses = [
        [pedido(estado: 'solicitado')],
        [pedido(estado: 'listo')],
        [pedido(estado: 'entregado')],
      ];
      when(getMyOrders.call).thenAnswer((_) async {
        final next = responses.first;
        if (responses.length > 1) responses = responses.sublist(1);
        return Success(next);
      });
      final vm = OrdersViewModel(getMyOrders, _MockStartPayment());
      addTearDown(vm.close);

      await vm.load();
      expect(vm.state.orders.single.estado, OrderStatus.solicitado);

      await tester.pump(const Duration(seconds: 3));
      expect(vm.state.orders.single.estado, OrderStatus.listo);

      await tester.pump(const Duration(seconds: 3));
      expect(vm.state.orders.single.estado, OrderStatus.entregado);

      // Todo terminado: deja de consultar.
      await tester.pump(const Duration(seconds: 30));
      verify(getMyOrders.call).called(3);
    });

    testWidgets('en segundo plano no consulta y al volver actualiza', (
      tester,
    ) async {
      when(
        getMyOrders.call,
      ).thenAnswer((_) async => Success([pedido(estado: 'confirmado')]));
      final vm = OrdersViewModel(getMyOrders, _MockStartPayment());
      addTearDown(vm.close);
      await vm.load();

      vm.pause();
      await tester.pump(const Duration(seconds: 30));
      verify(getMyOrders.call).called(1);

      vm.resume();
      await tester.pump();
      verify(getMyOrders.call).called(1);
      vm.pause();
    });

    testWidgets('si falla una actualización conserva los pedidos', (
      tester,
    ) async {
      final vm = OrdersViewModel(getMyOrders, _MockStartPayment());
      addTearDown(vm.close);
      when(
        getMyOrders.call,
      ).thenAnswer((_) async => Success([pedido(estado: 'confirmado')]));
      await vm.load();
      when(
        getMyOrders.call,
      ).thenAnswer((_) async => const Failed(NetworkFailure('Sin conexión')));

      await vm.load();

      expect(vm.state.status, OrdersStatus.ready);
      expect(vm.state.orders, hasLength(1));
      expect(vm.state.error, const NetworkFailure('Sin conexión'));
      vm.pause();
    });
  });

  group('vistas', () {
    late _MockGetMyOrders getMyOrders;
    late _MockStartPayment startPayment;
    late OrdersViewModel viewModel;
    late List<Uri> opened;

    setUp(() {
      getMyOrders = _MockGetMyOrders();
      startPayment = _MockStartPayment();
      viewModel = OrdersViewModel(getMyOrders, startPayment);
      opened = [];
    });

    tearDown(() => viewModel.close());

    Future<void> pump(
      WidgetTester tester,
      List<Order> orders, {
      String location = '/pedidos',
      Result<List<Order>>? answer,
      bool cardPaymentEnabled = true,
      Uri? Function(int)? reviewUriOf,
      OrderRatingViewModel Function(int)? createRatingViewModel,
    }) async {
      when(getMyOrders.call).thenAnswer((_) async => answer ?? Success(orders));
      await viewModel.load();
      viewModel.pause();
      final router = GoRouter(
        initialLocation: location,
        routes: [
          GoRoute(
            path: '/pedidos',
            builder: (_, _) => const OrdersView(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => OrderDetailView(
                  orderId: int.parse(state.pathParameters['id']!),
                  cardPaymentEnabled: cardPaymentEnabled,
                  reviewUriOf: reviewUriOf,
                  createRatingViewModel: createRatingViewModel,
                  openLink: (url) async {
                    opened.add(url);
                    return true;
                  },
                  openPage: (url) async {
                    opened.add(url);
                    return true;
                  },
                ),
                routes: [
                  GoRoute(
                    path: 'pago',
                    builder: (_, state) => PaymentResultView(
                      orderId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
            ],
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

    testWidgets('separa en curso y anteriores', (tester) async {
      await pump(tester, [
        pedido(id: 7, estado: 'listo'),
        pedido(id: 5, estado: 'entregado'),
      ]);

      expect(find.text('En curso'), findsOneWidget);
      expect(find.text('Anteriores'), findsOneWidget);
      expect(find.text('Pedido #7'), findsOneWidget);
      expect(find.text('Listo para retirar'), findsOneWidget);
      expect(find.text('Entregado'), findsOneWidget);
    });

    testWidgets('el detalle muestra el avance, los productos y el pago', (
      tester,
    ) async {
      await pump(tester, [
        pedido(
          estado: 'en preparación',
          pago: {'valor': 6, 'metodo_pago': 'efectivo', 'estado': 'aprobado'},
        ),
      ]);

      await tester.tap(find.byKey(const Key('order_42')));
      await tester.pumpAndSettle();

      expect(find.text('Pedido #42'), findsOneWidget);
      expect(find.byKey(const Key('order_step_enPreparacion')), findsOneWidget);
      expect(find.text('Almuerzo'), findsOneWidget);
      expect(find.text('2 × \$2.50'), findsOneWidget);
      expect(find.text('\$6.00'), findsWidgets);
      await tester.scrollUntilVisible(find.text('Aprobado'), 200);
      expect(find.text('Efectivo'), findsOneWidget);
    });

    testWidgets('el lector de pantalla oye si cada paso está hecho, es el '
        'actual o falta (A11Y-03)', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, [pedido(estado: 'en preparación')]);
      await tester.tap(find.byKey(const Key('order_42')));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(
          find.byKey(const Key('order_step_semantics_confirmado')),
        ),
        matchesSemantics(label: 'Confirmado: completado'),
      );
      expect(
        tester.getSemantics(
          find.byKey(const Key('order_step_semantics_enPreparacion')),
        ),
        matchesSemantics(
          label: 'En preparación: estado actual',
          isSelected: true,
          hasSelectedState: true,
        ),
      );
      expect(
        tester.getSemantics(
          find.byKey(const Key('order_step_semantics_entregado')),
        ),
        matchesSemantics(label: 'Entregado: pendiente'),
      );
      semantics.dispose();
    });

    group('reseña en Google (RF-88, RN-76)', () {
      final reviewUrl = Uri.parse(
        'https://search.google.com/local/writereview?placeid=ChIJx',
      );
      Uri? Function(int) withId(List<int> asked) => (id) {
        asked.add(id);
        return id == 7 ? reviewUrl : null;
      };

      testWidgets('un pedido entregado con id de Google invita y abre el '
          'formulario', (tester) async {
        final asked = <int>[];
        await pump(tester, [
          pedido(estado: 'entregado', sucursalId: 7),
        ], reviewUriOf: withId(asked));
        await tester.tap(find.byKey(const Key('order_42')));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.byKey(const Key('order_review_card')),
          200,
        );
        expect(find.text('¿Cómo te fue?'), findsOneWidget);
        expect(asked, contains(7));
        await tester.ensureVisible(
          find.byKey(const Key('order_review_action')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('order_review_action')));
        await tester.pumpAndSettle();
        expect(opened, [reviewUrl]);
      });

      testWidgets('no aparece en pedidos en curso ni cancelados', (
        tester,
      ) async {
        for (final estado in ['solicitado', 'listo', 'cancelado']) {
          await pump(tester, [
            pedido(estado: estado, sucursalId: 7),
          ], reviewUriOf: withId([]));
          await tester.tap(find.byKey(const Key('order_42')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('order_review_card')), findsNothing);
        }
      });

      testWidgets('no aparece sin id de Google ni sin sucursal', (
        tester,
      ) async {
        await pump(tester, [
          pedido(estado: 'entregado', sucursalId: 8),
        ], reviewUriOf: withId([]));
        await tester.tap(find.byKey(const Key('order_42')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('order_review_card')), findsNothing);

        await pump(tester, [
          pedido(estado: 'entregado'),
        ], reviewUriOf: withId([]));
        await tester.tap(find.byKey(const Key('order_42')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('order_review_card')), findsNothing);
      });
    });

    testWidgets('un pedido cancelado lo explica', (tester) async {
      await pump(tester, [pedido(estado: 'cancelado')]);

      await tester.tap(find.byKey(const Key('order_42')));
      await tester.pumpAndSettle();

      expect(find.textContaining('canceló este pedido'), findsOneWidget);
      expect(find.byKey(const Key('order_step_solicitado')), findsNothing);
      expect(find.byKey(const Key('order_pay_card')), findsNothing);
    });

    testWidgets('con pago_tarjeta_activo en falso se paga en caja (CA-52)', (
      tester,
    ) async {
      await pump(tester, [pedido()], cardPaymentEnabled: false);
      await tester.tap(find.byKey(const Key('order_42')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('order_pay_card')), findsNothing);
      final cashOnly = find.byKey(const Key('order_pay_cash_only'));
      await tester.scrollUntilVisible(cashOnly, 200);
      expect(
        find.text(
          'El pago con tarjeta no está disponible por ahora. '
          'Paga en la caja del restaurante.',
        ),
        findsOneWidget,
      );
    });

    Future<void> tapPay(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('order_42')));
      await tester.pumpAndSettle();
      final pay = find.byKey(const Key('order_pay_card'));
      await tester.scrollUntilVisible(pay, 200);
      await tester.ensureVisible(pay);
      await tester.pumpAndSettle();
      await tester.tap(pay);
      await tester.pumpAndSettle();
    }

    testWidgets('Pagar con tarjeta abre la página de Payphone', (tester) async {
      final url = Uri.parse(
        'https://pay.payphonetodoesposible.com/PayWithCard/x',
      );
      when(() => startPayment(42)).thenAnswer((_) async => Success(url));
      await pump(tester, [pedido()]);

      await tapPay(tester);

      expect(find.text('Pagar \$6.00 con tarjeta'), findsOneWidget);
      verify(() => startPayment(42)).called(1);
      expect(opened, [url]);
      expect(viewModel.state.payingOrderId, isNull);
      expect(viewModel.takeAwaitedPayment(), 42);
    });

    testWidgets('si no se puede iniciar el pago muestra el motivo', (
      tester,
    ) async {
      when(() => startPayment(42)).thenAnswer(
        (_) async => const Failed(ServerFailure('Pago no disponible')),
      );
      await pump(tester, [pedido()]);

      await tapPay(tester);

      expect(find.text('Pago no disponible'), findsOneWidget);
      expect(opened, isEmpty);
    });

    testWidgets('un pedido pagado no ofrece pagar', (tester) async {
      await pump(tester, [
        pedido(
          pago: {'valor': 6, 'metodo_pago': 'tarjeta', 'estado': 'aprobado'},
        ),
      ]);

      await tester.tap(find.byKey(const Key('order_42')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('order_pay_card')), findsNothing);
    });

    final pagoTarjeta = {
      'fecha': '2026-11-16T17:03:40.750Z',
      'valor': 6,
      'metodo_pago': 'tarjeta',
      'numero_referencia': 'Payphone 987654',
      'estado': 'aprobado',
    };

    testWidgets('el resultado del pago muestra monto, referencia y estado', (
      tester,
    ) async {
      await pump(tester, [
        pedido(pago: pagoTarjeta),
      ], location: '/pedidos/42/pago');

      expect(find.text('¡Pago aprobado!'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('payment_result_amount')))
            .data,
        '\$6.00',
      );
      expect(find.text('Payphone 987654'), findsOneWidget);
      expect(find.text('Aprobado'), findsOneWidget);
      expect(find.text('Tarjeta'), findsOneWidget);
      expect(find.text('Pedido #42'), findsOneWidget);

      await tester.tap(find.byKey(const Key('payment_result_view_order')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('order_total')), findsOneWidget);
    });

    testWidgets('la referencia del pago se puede copiar (UX-19)', (
      tester,
    ) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(tester, [
        pedido(pago: pagoTarjeta),
      ], location: '/pedidos/42/pago');

      await tester.tap(find.byKey(const Key('payment_result_copy')));
      await tester.pump();

      expect(copied, ['Payphone 987654']);
      expect(find.text('Referencia copiada'), findsOneWidget);
    });

    testWidgets('si falla la carga al volver de Payphone ofrece reintentar', (
      tester,
    ) async {
      await pump(
        tester,
        [],
        location: '/pedidos/42/pago',
        answer: const Failed(NetworkFailure('Sin conexión')),
      );

      expect(find.byKey(const Key('payment_result_error')), findsOneWidget);
      expect(find.text('No encontramos este pedido.'), findsNothing);

      when(
        getMyOrders.call,
      ).thenAnswer((_) async => Success([pedido(pago: pagoTarjeta)]));
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      viewModel.pause();

      expect(find.text('¡Pago aprobado!'), findsOneWidget);
    });

    testWidgets('si no hay pago lo explica y no cobra nada', (tester) async {
      await pump(tester, [pedido()], location: '/pedidos/42/pago');

      expect(find.byKey(const Key('payment_result_none')), findsOneWidget);
      expect(find.text('No se registró el pago'), findsOneWidget);
    });

    testWidgets(
      'el pago del detalle muestra la referencia y abre el resultado',
      (tester) async {
        await pump(tester, [pedido(pago: pagoTarjeta)]);
        await tester.tap(find.byKey(const Key('order_42')));
        await tester.pumpAndSettle();

        final payment = find.byKey(const Key('order_payment'));
        await tester.scrollUntilVisible(payment, 200);
        expect(find.text('Tarjeta · Payphone 987654'), findsOneWidget);

        await tester.tap(payment);
        await tester.pumpAndSettle();
        expect(find.text('Resultado del pago'), findsOneWidget);
      },
    );
  });
}
