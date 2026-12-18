import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_orders_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/start_card_payment_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/orders_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/pickup_code_card.dart';

import 'orders_test.dart' show pedidoJson;

class _MockGetMyOrders extends Mock implements GetMyOrdersUseCase {}

class _MockStartPayment extends Mock implements StartCardPaymentUseCase {}

Map<String, dynamic> _json({
  String estado = 'confirmado',
  String modalidad = 'en línea',
  Object? codigo = '4821',
}) => pedidoJson(estado: estado)
  ..['modalidad'] = modalidad
  ..['codigo_retiro'] = codigo;

void main() {
  group('datos', () {
    test('lee el código de retiro de 4 dígitos', () {
      expect(OrderModel.fromJson(_json()).codigoRetiro, '4821');
      expect(OrderModel.fromJson(_json(codigo: '0007')).codigoRetiro, '0007');
    });

    test('sin código, o con uno mal formado, es «sin código»', () {
      expect(OrderModel.fromJson(_json(codigo: null)).codigoRetiro, isNull);
      expect(OrderModel.fromJson(_json(codigo: '12')).codigoRetiro, isNull);
      expect(OrderModel.fromJson(_json(codigo: 4821)).codigoRetiro, isNull);
      expect(OrderModel.fromJson(_json(codigo: 'abcd')).codigoRetiro, isNull);
    });

    test('solo se muestra en pedidos en línea que no terminaron', () {
      bool shows(String estado, {String modalidad = 'en línea'}) =>
          OrderModel.fromJson(
            _json(estado: estado, modalidad: modalidad),
          ).showsPickupCode;

      for (final estado in [
        'solicitado',
        'confirmado',
        'en preparación',
        'listo',
      ]) {
        expect(shows(estado), isTrue, reason: estado);
      }
      expect(shows('entregado'), isFalse);
      expect(shows('cancelado'), isFalse);
      expect(shows('confirmado', modalidad: 'presencial'), isFalse);
      expect(
        OrderModel.fromJson(pedidoJson()).showsPickupCode,
        isFalse,
        reason: 'sin código',
      );
    });
  });

  test('los dígitos se leen uno por uno', () {
    expect(pickupCodeSpoken('4821'), '4, 8, 2, 1');
  });

  group('vistas', () {
    late _MockGetMyOrders getMyOrders;
    late OrdersViewModel viewModel;

    setUp(() {
      getMyOrders = _MockGetMyOrders();
      viewModel = OrdersViewModel(getMyOrders, _MockStartPayment());
    });

    tearDown(() => viewModel.close());

    Future<void> pumpApp(
      WidgetTester tester,
      Map<String, dynamic> json,
      Widget Function() home,
    ) async {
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
        routes: [GoRoute(path: '/', builder: (_, _) => home())],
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

    testWidgets('el detalle muestra la tarjeta grande y la indicación', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, _json(), () => const OrderDetailView(orderId: 42));

      expect(find.text('Tu código de retiro'), findsOneWidget);
      expect(find.text('4 8 2 1'), findsOneWidget);
      expect(find.text('Dilo en caja al retirar'), findsOneWidget);
      // Los dígitos van en letra grande.
      final style = tester
          .widget<Text>(find.byKey(const Key('order_pickup_code_digits')))
          .style;
      expect(style?.fontSize, greaterThanOrEqualTo(40));
      // El lector los dice uno por uno.
      expect(
        find.bySemanticsLabel(RegExp(r'Tu código de retiro: 4, 8, 2, 1')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('un pedido entregado, cancelado o presencial no lo muestra', (
      tester,
    ) async {
      for (final json in [
        _json(estado: 'entregado'),
        _json(estado: 'cancelado'),
        _json(modalidad: 'presencial'),
        _json(codigo: null),
      ]) {
        await pumpApp(tester, json, () => const OrderDetailView(orderId: 42));
        expect(find.byKey(const Key('order_pickup_code')), findsNothing);
      }
    });

    testWidgets('la tarjeta del pedido en curso muestra el código', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, _json(), () => const OrdersView());

      expect(find.byKey(const Key('order_card_pickup_code')), findsOneWidget);
      expect(find.text('Código de retiro: 4 8 2 1'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'código de retiro: 4, 8, 2, 1')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('la tarjeta de un pedido entregado no lo muestra', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _json(estado: 'entregado'),
        () => const OrdersView(),
      );

      expect(find.byKey(const Key('order_card_pickup_code')), findsNothing);
    });
  });
}
