import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_orders_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/start_card_payment_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';

import 'orders_test.dart' show pedidoJson;

class _MockGetMyOrders extends Mock implements GetMyOrdersUseCase {}

class _MockStartPayment extends Mock implements StartCardPaymentUseCase {}

Map<String, dynamic> _json({
  String estado = 'en preparación',
  String? horaRetiro,
  String? listoEstimadoEn,
  String? nota = 'sin cebolla',
}) {
  final json = pedidoJson(estado: estado, sucursalId: 3);
  (json['detalles'] as List).first['nota'] = nota;
  if (horaRetiro != null) json['hora_retiro'] = horaRetiro;
  if (listoEstimadoEn != null) json['listo_estimado_en'] = listoEstimadoEn;
  return json;
}

void main() {
  group('datos', () {
    test('lee hora de retiro, hora estimada, notas e id de producto', () {
      final order = OrderModel.fromJson(
        _json(
          horaRetiro: '2026-12-08T18:30:00.000Z',
          listoEstimadoEn: '2026-12-08T18:45:00Z',
        ),
      );

      expect(order.horaRetiro, DateTime.utc(2026, 12, 8, 18, 30).toLocal());
      expect(
        order.listoEstimadoEn,
        DateTime.utc(2026, 12, 8, 18, 45).toLocal(),
      );
      expect(order.lines.first.nota, 'sin cebolla');
      expect(order.lines.first.productoId, 1);
      expect(order.lines.last.nota, isNull);
      expect(order.showsReadyEstimate, isTrue);
    });

    test('todos los campos nuevos son opcionales', () {
      final order = OrderModel.fromJson(pedidoJson());

      expect(order.horaRetiro, isNull);
      expect(order.listoEstimadoEn, isNull);
      expect(order.lines.every((l) => l.nota == null), isTrue);
      expect(order.showsReadyEstimate, isFalse);
    });

    test('ignora valores que no son fechas ni textos', () {
      final json = _json(nota: '   ')
        ..['hora_retiro'] = 'ayer'
        ..['listo_estimado_en'] = 5;

      final order = OrderModel.fromJson(json);

      expect(order.horaRetiro, isNull);
      expect(order.listoEstimadoEn, isNull);
      expect(order.lines.first.nota, isNull);
    });

    test('toma el id del producto de producto_id si el detalle lo trae', () {
      final json = _json();
      (json['detalles'] as List).first['producto_id'] = 77;

      expect(OrderModel.fromJson(json).lines.first.productoId, 77);
    });

    test('la hora estimada solo aplica a pedidos que aún no están listos', () {
      for (final estado in ['listo', 'entregado', 'cancelado']) {
        final order = OrderModel.fromJson(
          _json(estado: estado, listoEstimadoEn: '2026-12-08T18:45:00Z'),
        );
        expect(order.showsReadyEstimate, isFalse, reason: estado);
      }
    });

    test('se puede pedir de nuevo un pedido entregado o cancelado', () {
      bool can(String estado) =>
          OrderModel.fromJson(_json(estado: estado)).canReorder;

      expect(can('entregado'), isTrue);
      expect(can('cancelado'), isTrue);
      expect(can('solicitado'), isFalse);
      expect(can('listo'), isFalse);
    });
  });

  group('detalle del pedido', () {
    late _MockGetMyOrders getMyOrders;
    late OrdersViewModel viewModel;
    late List<Order> reordered;
    late Result<bool> reorderAnswer;

    setUp(() {
      getMyOrders = _MockGetMyOrders();
      viewModel = OrdersViewModel(getMyOrders, _MockStartPayment());
      reordered = [];
      reorderAnswer = const Success(true);
    });

    tearDown(() => viewModel.close());

    Future<void> pump(
      WidgetTester tester,
      Map<String, dynamic> json, {
      bool withReorder = true,
    }) async {
      // Pantalla alta: la lista no deja nada fuera de la vista.
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 2400);
      addTearDown(tester.view.reset);
      when(
        getMyOrders.call,
      ).thenAnswer((_) async => Success([OrderModel.fromJson(json)]));
      await viewModel.load();
      viewModel.pause();
      final router = GoRouter(
        initialLocation: '/pedidos/42',
        routes: [
          GoRoute(
            path: '/pedidos/:id',
            builder: (_, _) => OrderDetailView(
              orderId: 42,
              clock: () => DateTime.now(),
              onReorder: withReorder
                  ? (order) async {
                      reordered.add(order);
                      return reorderAnswer;
                    }
                  : null,
            ),
          ),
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

    String isoIn(Duration d) => DateTime.now().add(d).toUtc().toIso8601String();

    testWidgets('muestra las notas bajo cada producto', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, _json());

      expect(find.text('Nota: sin cebolla'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Nota: sin cebolla')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('en curso muestra el retiro programado y «Listo aprox.»', (
      tester,
    ) async {
      await pump(
        tester,
        _json(
          horaRetiro: isoIn(const Duration(hours: 1)),
          listoEstimadoEn: isoIn(const Duration(minutes: 30)),
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(const Key('order_pickup')),
          matching: find.textContaining('Retiro programado: '),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('order_ready_estimate')),
          matching: find.textContaining('Listo aprox. a las '),
        ),
        findsOneWidget,
      );
    });

    testWidgets('sin esos datos no hay filas de retiro ni de estimado', (
      tester,
    ) async {
      await pump(tester, _json());

      expect(find.byKey(const Key('order_pickup')), findsNothing);
      expect(find.byKey(const Key('order_ready_estimate')), findsNothing);
    });

    testWidgets('un pedido listo ya no muestra la hora estimada', (
      tester,
    ) async {
      await pump(
        tester,
        _json(
          estado: 'listo',
          listoEstimadoEn: isoIn(const Duration(minutes: 30)),
        ),
      );

      expect(find.byKey(const Key('order_ready_estimate')), findsNothing);
    });

    testWidgets('«Pedir de nuevo» solo en entregados y cancelados', (
      tester,
    ) async {
      await pump(tester, _json(estado: 'en preparación'));
      expect(find.byKey(const Key('order_reorder')), findsNothing);

      await pump(tester, _json(estado: 'entregado'));
      expect(find.text('Pedir de nuevo'), findsOneWidget);

      await pump(tester, _json(estado: 'cancelado'));
      expect(find.text('Pedir de nuevo'), findsOneWidget);

      await pump(tester, _json(estado: 'entregado'), withReorder: false);
      expect(find.byKey(const Key('order_reorder')), findsNothing);
    });

    testWidgets('al tocarlo arma el carrito y lleva a él', (tester) async {
      await pump(tester, _json(estado: 'entregado'));

      await tester.ensureVisible(find.byKey(const Key('order_reorder')));
      await tester.tap(find.byKey(const Key('order_reorder')));
      await tester.pumpAndSettle();

      expect(reordered.single.id, 42);
      expect(find.text('carrito'), findsOneWidget);
    });

    testWidgets('si el cliente cancela el cambio de sucursal, se queda', (
      tester,
    ) async {
      reorderAnswer = const Success(false);
      await pump(tester, _json(estado: 'entregado'));

      await tester.ensureVisible(find.byKey(const Key('order_reorder')));
      await tester.tap(find.byKey(const Key('order_reorder')));
      await tester.pumpAndSettle();

      expect(find.text('carrito'), findsNothing);
      expect(find.byKey(const Key('order_reorder')), findsOneWidget);
    });

    testWidgets('sin red avisa con «Reintentar», que vuelve a probar', (
      tester,
    ) async {
      reorderAnswer = const Failed(NetworkFailure('Sin conexión'));
      await pump(tester, _json(estado: 'entregado'));

      await tester.ensureVisible(find.byKey(const Key('order_reorder')));
      await tester.tap(find.byKey(const Key('order_reorder')));
      await tester.pumpAndSettle();

      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.text('carrito'), findsNothing);

      reorderAnswer = const Success(true);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(reordered, hasLength(2));
      expect(find.text('carrito'), findsOneWidget);
    });

    testWidgets('si nada está disponible lo dice, sin «Reintentar»', (
      tester,
    ) async {
      reorderAnswer = Failed(ValidationFailure(MessageCode.reorderNothing));
      await pump(tester, _json(estado: 'entregado'));

      await tester.ensureVisible(find.byKey(const Key('order_reorder')));
      await tester.tap(find.byKey(const Key('order_reorder')));
      await tester.pumpAndSettle();

      expect(
        find.text('Ningún producto de ese pedido está disponible ahora.'),
        findsOneWidget,
      );
      expect(find.text('Reintentar'), findsNothing);
    });
  });
}
