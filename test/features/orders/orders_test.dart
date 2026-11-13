import 'package:flutter/material.dart';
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
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/orders_view.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

/// Un pedido como lo devuelve `GET /pedidos/mios`.
Map<String, dynamic> pedidoJson({
  int id = 42,
  String estado = 'solicitado',
  Map<String, dynamic>? pago,
}) => {
  'id': id,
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
}) => OrderModel.fromJson(pedidoJson(id: id, estado: estado, pago: pago));

class _MockRepository extends Mock implements OrdersRepository {}

class _MockGetMyOrders extends Mock implements GetMyOrdersUseCase {}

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
      expect(
        order.payment,
        const Payment(
          valor: 6,
          metodo: PaymentMethod.tarjeta,
          estado: PaymentStatus.pendiente,
        ),
      );
    });

    test('un estado desconocido es una respuesta inválida', () {
      expect(
        () => OrderModel.fromJson(pedidoJson(estado: 'otro')),
        throwsA(isA<ServerException>()),
      );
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
      final vm = OrdersViewModel(getMyOrders);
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
      final vm = OrdersViewModel(getMyOrders);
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
      final vm = OrdersViewModel(getMyOrders);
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
    late OrdersViewModel viewModel;

    setUp(() {
      getMyOrders = _MockGetMyOrders();
      viewModel = OrdersViewModel(getMyOrders);
    });

    tearDown(() => viewModel.close());

    Future<void> pump(WidgetTester tester, List<Order> orders) async {
      when(getMyOrders.call).thenAnswer((_) async => Success(orders));
      await viewModel.load();
      viewModel.pause();
      final router = GoRouter(
        initialLocation: '/pedidos',
        routes: [
          GoRoute(
            path: '/pedidos',
            builder: (_, _) => const OrdersView(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => OrderDetailView(
                  orderId: int.parse(state.pathParameters['id']!),
                ),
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

    testWidgets('un pedido cancelado lo explica', (tester) async {
      await pump(tester, [pedido(estado: 'cancelado')]);

      await tester.tap(find.byKey(const Key('order_42')));
      await tester.pumpAndSettle();

      expect(find.textContaining('canceló este pedido'), findsOneWidget);
      expect(find.byKey(const Key('order_step_solicitado')), findsNothing);
    });
  });
}
