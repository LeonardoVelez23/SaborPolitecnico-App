import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/repositories/orders_repository.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_orders_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/rate_order_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/start_card_payment_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/order_rating_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/star_rating_input.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';
import 'orders_test.dart' show pedidoJson;

class _MockRepository extends Mock implements OrdersRepository {}

class _MockGetMyOrders extends Mock implements GetMyOrdersUseCase {}

class _MockStartPayment extends Mock implements StartCardPaymentUseCase {}

Order _order({String estado = 'entregado', Object? calificacion}) =>
    OrderModel.fromJson({
      ...pedidoJson(estado: estado),
      'calificacion': calificacion,
    });

void main() {
  group('modelo', () {
    test(
      'calificacion 1 a 5 se lee; null o fuera de rango es sin calificar',
      () {
        expect(_order(calificacion: 4).calificacion, 4);
        expect(_order().calificacion, isNull);
        expect(_order(calificacion: 7).calificacion, isNull);
        expect(_order(calificacion: 0).calificacion, isNull);
      },
    );

    test('canRate solo entregado y sin calificación', () {
      expect(_order().canRate, isTrue);
      expect(_order(calificacion: 5).canRate, isFalse);
      expect(_order(estado: 'listo').canRate, isFalse);
      expect(_order(estado: 'cancelado').canRate, isFalse);
    });
  });

  group('datasource', () {
    test('POST pedidos/:id/calificacion con las estrellas', () async {
      final adapter = StubAdapter(
        statusCode: 201,
        body: {
          'success': true,
          'data': {'pedido_id': 42, 'estrellas': 4},
        },
      );
      final stars = await OrdersRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).rateOrder(42, 4);
      expect(stars, 4);
      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, 'pedidos/42/calificacion');
      expect(adapter.lastRequest!.data, {'estrellas': 4});
    });
  });

  group('RateOrderUseCase', () {
    test('delega en el repositorio', () async {
      final repo = _MockRepository();
      when(
        () => repo.rateOrder(42, 5),
      ).thenAnswer((_) async => const Success(5));
      expect(await RateOrderUseCase(repo)(42, 5), const Success(5));
    });
  });

  group('OrderRatingViewModel', () {
    late _MockRepository repo;
    late OrderRatingViewModel vm;

    setUp(() {
      repo = _MockRepository();
      vm = OrderRatingViewModel(RateOrderUseCase(repo), orderId: 42);
    });
    tearDown(() => vm.close());

    test('sin selección no envía', () async {
      expect(vm.state.canSubmit, isFalse);
      expect(await vm.submit(), isFalse);
      verifyNever(() => repo.rateOrder(any(), any()));
    });

    test('ignora valores fuera de 1 a 5', () {
      vm
        ..select(0)
        ..select(6);
      expect(vm.state.selected, isNull);
    });

    test('éxito: guarda las estrellas y no permite reenviar', () async {
      when(
        () => repo.rateOrder(42, 4),
      ).thenAnswer((_) async => const Success(4));
      vm.select(4);
      expect(await vm.submit(), isTrue);
      expect(vm.state.rated, 4);
      expect(vm.state.submitting, isFalse);
      expect(await vm.submit(), isFalse);
      verify(() => repo.rateOrder(42, 4)).called(1);
    });

    test(
      '409: muestra el mensaje del servidor y conserva la selección',
      () async {
        when(() => repo.rateOrder(42, 3)).thenAnswer(
          (_) async =>
              const Failed(ServerFailure('Ya calificaste', statusCode: 409)),
        );
        vm.select(3);
        expect(await vm.submit(), isFalse);
        expect(vm.state.error?.message, 'Ya calificaste');
        expect(vm.state.selected, 3);
        expect(vm.state.rated, isNull);
      },
    );

    test('error de red: conserva la selección y deja reintentar', () async {
      when(
        () => repo.rateOrder(42, 2),
      ).thenAnswer((_) async => const Failed(NetworkFailure('Sin conexión')));
      vm.select(2);
      await vm.submit();
      expect(vm.state.error, isA<NetworkFailure>());
      expect(vm.state.canSubmit, isTrue);

      when(
        () => repo.rateOrder(42, 2),
      ).thenAnswer((_) async => const Success(2));
      expect(await vm.submit(), isTrue);
      expect(vm.state.error, isNull);
    });

    test('elegir otra estrella limpia el error', () async {
      when(
        () => repo.rateOrder(42, 2),
      ).thenAnswer((_) async => const Failed(NetworkFailure('Sin conexión')));
      vm.select(2);
      await vm.submit();
      vm.select(5);
      expect(vm.state.error, isNull);
      expect(vm.state.selected, 5);
    });
  });

  group('StarRatingInput', () {
    Future<void> pump(
      WidgetTester tester, {
      int? value,
      ValueChanged<int>? onChanged,
      double scale = 1,
    }) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: StarRatingInput(value: value, onChanged: onChanged ?? (_) {}),
        ),
      ),
    );

    testWidgets('cada estrella mide al menos 48 dp y es tocable', (
      tester,
    ) async {
      final tapped = <int>[];
      await pump(tester, onChanged: tapped.add, scale: 2);
      for (var star = 1; star <= 5; star++) {
        final size = tester.getSize(find.byKey(Key('star_$star')));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
      await tester.tap(find.byKey(const Key('star_3')));
      expect(tapped, [3]);
    });

    testWidgets('semántica: «1 estrella»…«5 estrellas» y la elegida', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, value: 2);
      final labels = [
        for (var star = 1; star <= 5; star++)
          tester.getSemantics(find.byKey(Key('star_semantics_$star'))),
      ];
      expect(labels.map((s) => s.label), [
        '1 estrella',
        '2 estrellas',
        '3 estrellas',
        '4 estrellas',
        '5 estrellas',
      ]);
      expect(labels[1].flagsCollection.isSelected, isNotNull);
      expect(labels[1].flagsCollection.isSelected.name, 'isTrue');
      expect(labels[0].flagsCollection.isSelected.name, 'isFalse');
      handle.dispose();
    });

    testWidgets('las elegidas van llenas y el resto en contorno', (
      tester,
    ) async {
      await pump(tester, value: 3);
      expect(find.byIcon(Icons.star), findsNWidgets(3));
      expect(find.byIcon(Icons.star_border), findsNWidgets(2));
    });
  });

  group('tarjeta en el detalle del pedido', () {
    late _MockRepository repo;
    late _MockGetMyOrders getMyOrders;
    late OrdersViewModel orders;

    setUp(() {
      repo = _MockRepository();
      getMyOrders = _MockGetMyOrders();
      orders = OrdersViewModel(getMyOrders, _MockStartPayment());
    });
    tearDown(() => orders.close());

    Future<void> pump(
      WidgetTester tester,
      List<Order> list, {
      bool enabled = true,
    }) async {
      when(getMyOrders.call).thenAnswer((_) async => Success(list));
      await orders.load();
      orders.pause();
      await tester.pumpWidget(
        BlocProvider.value(
          value: orders,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: OrderDetailView(
              orderId: 42,
              createRatingViewModel: enabled
                  ? (id) => OrderRatingViewModel(
                      RateOrderUseCase(repo),
                      orderId: id,
                    )
                  : null,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> scrollToCard(WidgetTester tester) => tester.scrollUntilVisible(
      find.byKey(const Key('order_rating_card')),
      200,
    );

    testWidgets(
      'entregado sin calificar: estrellas y envío deshabilitado hasta '
      'elegir',
      (tester) async {
        await pump(tester, [_order()]);
        await scrollToCard(tester);

        expect(find.text('¿Cómo estuvo tu pedido?'), findsOneWidget);
        final submit = find.byKey(const Key('order_rate_submit'));
        expect(tester.widget<BusyButton>(submit).onPressed, isNull);

        await tester.tap(find.byKey(const Key('star_4')));
        await tester.pump();
        expect(tester.widget<BusyButton>(submit).onPressed, isNotNull);
      },
    );

    testWidgets('enviar: gracias, recarga Mis pedidos y muestra «Calificaste '
        'con 4 estrellas»', (tester) async {
      when(
        () => repo.rateOrder(42, 4),
      ).thenAnswer((_) async => const Success(4));
      await pump(tester, [_order()]);
      await scrollToCard(tester);
      await tester.tap(find.byKey(const Key('star_4')));
      await tester.pump();

      when(
        getMyOrders.call,
      ).thenAnswer((_) async => Success([_order(calificacion: 4)]));
      await tester.tap(find.byKey(const Key('order_rate_submit')));
      await tester.pumpAndSettle();

      verify(() => repo.rateOrder(42, 4)).called(1);
      verify(getMyOrders.call).called(2);
      expect(find.text('¡Gracias por tu calificación!'), findsOneWidget);
      expect(find.text('Calificaste con 4 estrellas'), findsOneWidget);
      expect(find.byKey(const Key('order_rate_submit')), findsNothing);
    });

    testWidgets(
      'error: ErrorBanner con el mensaje y la selección se conserva',
      (tester) async {
        when(() => repo.rateOrder(42, 5)).thenAnswer(
          (_) async => const Failed(
            ServerFailure('Ya calificaste este pedido', statusCode: 409),
          ),
        );
        await pump(tester, [_order()]);
        await scrollToCard(tester);
        await tester.tap(find.byKey(const Key('star_5')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('order_rate_submit')));
        await tester.pumpAndSettle();

        expect(find.text('Ya calificaste este pedido'), findsOneWidget);
        expect(find.byIcon(Icons.star), findsNWidgets(5));
        expect(
          tester
              .widget<BusyButton>(find.byKey(const Key('order_rate_submit')))
              .onPressed,
          isNotNull,
        );
      },
    );

    testWidgets('ya calificado: solo el texto, sin estrellas', (tester) async {
      await pump(tester, [_order(calificacion: 3)]);
      await scrollToCard(tester);
      expect(find.text('Calificaste con 3 estrellas'), findsOneWidget);
      expect(find.byKey(const Key('star_1')), findsNothing);
      expect(find.byKey(const Key('order_rate_submit')), findsNothing);
    });

    testWidgets('1 estrella va en singular', (tester) async {
      await pump(tester, [_order(calificacion: 1)]);
      await scrollToCard(tester);
      expect(find.text('Calificaste con 1 estrella'), findsOneWidget);
    });

    testWidgets('pedidos no entregados o sin viewmodel no ofrecen calificar', (
      tester,
    ) async {
      await pump(tester, [_order(estado: 'listo')]);
      expect(find.byKey(const Key('order_rating_card')), findsNothing);

      await pump(tester, [_order()], enabled: false);
      expect(find.byKey(const Key('order_rating_card')), findsNothing);
    });
  });
}
