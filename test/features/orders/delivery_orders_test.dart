import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_orders_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/start_card_payment_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/orders_view.dart';

import 'orders_test.dart' show pedidoJson;

class _MockGetMyOrders extends Mock implements GetMyOrdersUseCase {}

class _MockStartPayment extends Mock implements StartCardPaymentUseCase {}

Map<String, dynamic> _deliveryOrderJson({
  int id = 42,
  String estado = 'en camino',
  Map<String, dynamic>? pago,
  String? codigoRetiro = '4821',
  String? llegadaEstimadaEn = '2026-12-29T18:45:00.000Z',
}) => pedidoJson(id: id, estado: estado, pago: pago, sucursalId: 1)
  ..['modalidad'] = 'domicilio'
  ..['valor_total'] = 7.5
  ..['costo_envio'] = 1.5
  ..['codigo_retiro'] = codigoRetiro
  ..['en_camino_en'] = estado == 'en camino' || estado == 'entregado'
      ? '2026-12-29T18:20:00.000Z'
      : null
  ..['llegada_estimada_en'] = llegadaEstimadaEn
  ..['direccion_entrega'] = {
    'alias': 'Casa',
    'calle': 'Av. 10 de Agosto 123',
    'referencia': 'Portón azul',
    'latitud': -0.8462,
    'longitud': -80.1652,
  };

void main() {
  group('Order y OrderModel (domicilio y resiliencia)', () {
    test('lee domicilio, en camino, envío, dirección y llegada estimada', () {
      final order = OrderModel.fromJson(_deliveryOrderJson());

      expect(order.modalidad, OrderModality.domicilio);
      expect(order.estado, OrderStatus.enCamino);
      expect(order.isActive, isTrue);
      expect(order.isDelivery, isTrue);
      expect(order.costoEnvio, 1.5);
      expect(order.subtotalProductos, 6);
      expect(order.total, 7.5);
      expect(order.direccionEntrega?.alias, 'Casa');
      expect(order.direccionEntrega?.calle, 'Av. 10 de Agosto 123');
      expect(order.direccionEntrega?.referencia, 'Portón azul');
      expect(order.showsPickupCode, isTrue);
      expect(order.showsArrivalEstimate, isTrue);
      expect(order.canPayByCard, isFalse);
    });

    test('OrderStatus.flowFor incluye en camino solo en domicilio', () {
      expect(OrderStatus.flowFor(OrderModality.domicilio), [
        OrderStatus.solicitado,
        OrderStatus.confirmado,
        OrderStatus.enPreparacion,
        OrderStatus.listo,
        OrderStatus.enCamino,
        OrderStatus.entregado,
      ]);
      expect(
        OrderStatus.flowFor(OrderModality.enLinea),
        isNot(contains(OrderStatus.enCamino)),
      );
      expect(
        OrderStatus.flowFor(OrderModality.presencial),
        isNot(contains(OrderStatus.enCamino)),
      );
    });

    test('canPayByCard en domicilio se oculta desde en camino', () {
      for (final estado in [
        'solicitado',
        'confirmado',
        'en preparación',
        'listo',
      ]) {
        expect(
          OrderModel.fromJson(_deliveryOrderJson(estado: estado)).canPayByCard,
          isTrue,
          reason: estado,
        );
      }
      for (final estado in ['en camino', 'entregado', 'cancelado']) {
        expect(
          OrderModel.fromJson(_deliveryOrderJson(estado: estado)).canPayByCard,
          isFalse,
          reason: estado,
        );
      }
    });
  });

  group('vistas de pedidos a domicilio', () {
    late _MockGetMyOrders getMyOrders;
    late OrdersViewModel viewModel;

    setUp(() {
      getMyOrders = _MockGetMyOrders();
      viewModel = OrdersViewModel(getMyOrders, _MockStartPayment());
    });

    tearDown(() => viewModel.close());

    Future<void> pump(
      WidgetTester tester,
      Map<String, dynamic> json,
      Widget Function() home,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 2600);
      addTearDown(tester.view.reset);
      when(
        getMyOrders.call,
      ).thenAnswer((_) async => Success([OrderModel.fromJson(json)]));
      await viewModel.load();
      viewModel.pause();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => home()),
          GoRoute(
            path: '/carrito',
            builder: (_, _) => const Scaffold(body: Text('carrito')),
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

    testWidgets(
      'detalle domicilio en camino: 6 pasos, dirección, envío, llegada, código repartidor y sin tarjeta',
      (tester) async {
        await pump(
          tester,
          _deliveryOrderJson(estado: 'en camino'),
          () => const OrderDetailView(orderId: 42),
        );

        expect(find.byKey(const Key('order_step_enCamino')), findsOneWidget);
        expect(find.byKey(const Key('order_delivery_address')), findsOneWidget);
        expect(find.text('Casa'), findsOneWidget);
        expect(find.text('Av. 10 de Agosto 123'), findsOneWidget);
        expect(find.text('Portón azul'), findsOneWidget);
        expect(find.byKey(const Key('order_arrival_estimate')), findsOneWidget);
        expect(
          find.text('Dale este código al repartidor cuando recibas tu pedido'),
          findsOneWidget,
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('order_subtotal'))).data,
          '\$6.00',
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('order_delivery_cost')))
              .data,
          '\$1.50',
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('order_total'))).data,
          '\$7.50',
        );
        expect(find.byKey(const Key('order_pay_card')), findsNothing);
      },
    );

    testWidgets('detalle domicilio listo todavía ofrece pagar con tarjeta', (
      tester,
    ) async {
      await pump(
        tester,
        _deliveryOrderJson(estado: 'listo'),
        () => const OrderDetailView(orderId: 42),
      );

      expect(find.byKey(const Key('order_pay_card')), findsOneWidget);
    });

    testWidgets('detalle en línea NO muestra el paso en camino', (
      tester,
    ) async {
      await pump(
        tester,
        pedidoJson(estado: 'listo'),
        () => const OrderDetailView(orderId: 42),
      );

      expect(find.byKey(const Key('order_step_enCamino')), findsNothing);
    });

    testWidgets('Pedir de nuevo sigue funcionando en un domicilio entregado', (
      tester,
    ) async {
      var called = 0;
      await pump(
        tester,
        _deliveryOrderJson(estado: 'entregado', llegadaEstimadaEn: null),
        () => OrderDetailView(
          orderId: 42,
          onReorder: (_) async {
            called++;
            return const Success(true);
          },
        ),
      );

      await tester.tap(find.byKey(const Key('order_reorder')));
      await tester.pumpAndSettle();

      expect(called, 1);
      expect(find.text('carrito'), findsOneWidget);
    });

    testWidgets(
      'estado y modalidad desconocidos se muestran sin romper lista ni detalle',
      (tester) async {
        final unknown = pedidoJson(estado: 'empacando')
          ..['modalidad'] = 'programado_futuro';

        await pump(tester, unknown, () => const OrdersView());
        expect(find.text('empacando'), findsOneWidget);
        expect(find.textContaining('programado_futuro'), findsOneWidget);

        await pump(tester, unknown, () => const OrderDetailView(orderId: 42));
        expect(find.text('empacando'), findsOneWidget);
        expect(find.byKey(const Key('order_step_solicitado')), findsNothing);
      },
    );
  });
}
