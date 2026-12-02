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
import 'package:sabor_politecnico/features/orders/data/models/payment_record_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/payment_record.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_payments_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/payments_view.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

/// Un pago como lo devuelve `GET /pagos/mios`.
Map<String, dynamic> pagoJson({
  int id = 9,
  int pedidoId = 42,
  String fecha = '2026-11-13T17:05:00.000Z',
  num valor = 6,
  String metodo = 'tarjeta',
  String estado = 'aprobado',
  String? referencia = 'Payphone 123',
}) => {
  'id': id,
  'fecha': fecha,
  'valor': valor,
  'metodo_pago': metodo,
  'numero_referencia': referencia,
  'estado': estado,
  'pedido': {
    'id': pedidoId,
    'fecha': '2026-11-13',
    'hora': '12:05:00',
    'estado': 'entregado',
    'valor_total': valor,
  },
};

class _MockGetMyPayments extends Mock implements GetMyPaymentsUseCase {}

void main() {
  group('datos', () {
    test('lee el pago con su pedido', () {
      final pago = PaymentRecordModel.fromJson(pagoJson());

      expect(pago.id, 9);
      expect(pago.orderId, 42);
      expect(pago.valor, 6);
      expect(pago.metodo, PaymentMethod.tarjeta);
      expect(pago.estado, PaymentStatus.aprobado);
      expect(pago.referencia, 'Payphone 123');
      expect(pago.fecha, DateTime.utc(2026, 11, 13, 17, 5).toLocal());
    });

    test('sin referencia queda en null', () {
      expect(
        PaymentRecordModel.fromJson(pagoJson(referencia: '')).referencia,
        isNull,
      );
    });

    test('un método desconocido es una respuesta inválida', () {
      expect(
        () => PaymentRecordModel.fromJson(pagoJson(metodo: 'cripto')),
        throwsA(isA<ServerException>()),
      );
    });

    test('consulta GET pagos/mios', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': [pagoJson()],
        },
      );

      final pagos = await OrdersRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).getMyPayments();

      expect(adapter.lastRequest!.path, 'pagos/mios');
      expect(pagos.single.orderId, 42);
    });

    test('el total del mes suma solo los aprobados de ese mes', () {
      final pagos = [
        PaymentRecordModel.fromJson(pagoJson(valor: 6)),
        PaymentRecordModel.fromJson(pagoJson(id: 2, valor: 4)),
        PaymentRecordModel.fromJson(
          pagoJson(id: 3, valor: 10, estado: 'reembolsado'),
        ),
        PaymentRecordModel.fromJson(
          pagoJson(id: 4, valor: 7, fecha: '2026-10-20T17:00:00.000Z'),
        ),
      ];

      expect(pagos.approvedTotalInMonth(DateTime(2026, 11, 20)), 10);
    });
  });

  group('vista', () {
    late _MockGetMyPayments getMyPayments;
    late PaymentsViewModel viewModel;

    setUp(() {
      getMyPayments = _MockGetMyPayments();
      viewModel = PaymentsViewModel(getMyPayments);
    });

    tearDown(() => viewModel.close());

    Future<void> pump(
      WidgetTester tester,
      Result<List<PaymentRecord>> r,
    ) async {
      when(getMyPayments.call).thenAnswer((_) async => r);
      await viewModel.load();
      final router = GoRouter(
        initialLocation: '/perfil/pagos',
        routes: [
          GoRoute(
            path: '/perfil/pagos',
            builder: (_, _) => PaymentsView(now: DateTime(2026, 11, 20)),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    Text('detalle ${state.pathParameters['id']}'),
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

    testWidgets('lista los pagos con el total del mes', (tester) async {
      await pump(
        tester,
        Success([
          PaymentRecordModel.fromJson(pagoJson()),
          PaymentRecordModel.fromJson(
            pagoJson(id: 2, pedidoId: 7, metodo: 'efectivo', referencia: null),
          ),
        ]),
      );

      expect(find.text('Pedido #42'), findsOneWidget);
      expect(find.text('Pedido #7'), findsOneWidget);
      expect(find.text('Payphone 123'), findsOneWidget);
      expect(find.text('Aprobado'), findsNWidgets(2));
      expect(
        tester.widget<Text>(find.byKey(const Key('payments_month_total'))).data,
        r'$12.00',
      );
    });

    testWidgets('al tocar un pago abre el detalle del pedido', (tester) async {
      await pump(tester, Success([PaymentRecordModel.fromJson(pagoJson())]));

      await tester.tap(find.byKey(const Key('payment_9')));
      await tester.pumpAndSettle();

      expect(find.text('detalle 42'), findsOneWidget);
      // Se apila sobre Mis pagos: Atrás vuelve al historial (UX-18).
      expect(find.byType(PaymentsView, skipOffstage: false), findsOneWidget);
    });

    testWidgets('sin pagos muestra el estado vacío', (tester) async {
      await pump(tester, const Success([]));

      expect(find.text('Aún no tienes pagos'), findsOneWidget);
    });

    testWidgets('si falla muestra el error y reintenta', (tester) async {
      await pump(tester, const Failed(NetworkFailure('sin red')));

      expect(viewModel.state.status, PaymentsStatus.failure);
      when(getMyPayments.call).thenAnswer((_) async => const Success([]));
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();
      expect(find.text('Aún no tienes pagos'), findsOneWidget);
    });
  });
}
