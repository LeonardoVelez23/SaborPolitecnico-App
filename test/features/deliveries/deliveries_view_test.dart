import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';
import 'package:sabor_politecnico/features/deliveries/domain/repositories/deliveries_repository.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/complete_delivery_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/get_deliveries_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/mark_delivery_on_the_way_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/take_delivery_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_viewmodel.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/views/deliveries_view.dart';

final _now = DateTime(2026, 12, 29, 13);

DeliveryOrder _available({int id = 1, bool pagado = false}) => DeliveryOrder(
  id: id,
  estado: DeliveryStatus.listo,
  total: 8.5,
  lines: const [DeliveryLine(nombre: 'Seco de pollo', cantidad: 2)],
  isMine: false,
  distanciaKm: 1.8,
  pagado: pagado,
  readySince: _now.subtract(const Duration(minutes: 7)),
);

DeliveryOrder _mine({
  int id = 2,
  DeliveryStatus estado = DeliveryStatus.enCamino,
  bool pagado = false,
  bool bloqueado = false,
  String? phone = '0987654321',
}) => DeliveryOrder(
  id: id,
  estado: estado,
  total: 12.5,
  lines: const [
    DeliveryLine(nombre: 'Ceviche mixto', cantidad: 1, nota: 'sin cebolla'),
  ],
  isMine: true,
  pagado: pagado,
  codigoBloqueado: bloqueado,
  distanciaKm: 2.1,
  readySince: _now.subtract(const Duration(minutes: 10)),
  cliente: DeliveryCustomer(nombre: 'María Mera', telefono: phone),
  direccion: const DeliveryDestination(
    alias: 'Casa',
    calle: 'Calle Bolívar 456',
    referencia: 'Casa blanca con reja negra',
    latitud: -0.8462,
    longitud: -80.1652,
  ),
);

class _FakeDeliveriesRepository implements DeliveriesRepository {
  Result<DeliveriesBoard> board = const Success(DeliveriesBoard());
  Result<void> takeResult = const Success(null);
  Result<void> onTheWayResult = const Success(null);
  Result<void> completeResult = const Success(null);

  final takenIds = <int>[];
  final onTheWayIds = <int>[];
  final completedCalls = <(int, String, bool)>[];

  @override
  Future<Result<DeliveriesBoard>> getDeliveries() async => board;

  @override
  Future<Result<void>> takeDelivery(int orderId) async {
    takenIds.add(orderId);
    return takeResult;
  }

  @override
  Future<Result<void>> markOnTheWay(int orderId) async {
    onTheWayIds.add(orderId);
    return onTheWayResult;
  }

  @override
  Future<Result<void>> completeDelivery(
    int orderId, {
    required String pickupCode,
    required bool cashCollected,
  }) async {
    completedCalls.add((orderId, pickupCode, cashCollected));
    return completeResult;
  }
}

void main() {
  late _FakeDeliveriesRepository repository;
  late DeliveriesViewModel vm;
  late List<Uri> launchedUris;

  setUp(() {
    repository = _FakeDeliveriesRepository();
    launchedUris = [];
    vm = DeliveriesViewModel(
      GetDeliveriesUseCase(repository),
      TakeDeliveryUseCase(repository),
      MarkDeliveryOnTheWayUseCase(repository),
      CompleteDeliveryUseCase(repository),
      refreshInterval: Duration.zero,
      now: () => _now,
    );
  });

  tearDown(() => vm.close());

  Future<void> pump(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 2400);
    addTearDown(tester.view.reset);
    await vm.load();
    await tester.pumpWidget(
      BlocProvider<DeliveriesViewModel>.value(
        value: vm,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: DeliveriesView(
            openUrl: (uri) async {
              launchedUris.add(uri);
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('muestra estado vacío cuando no hay entregas', (tester) async {
    await pump(tester);
    expect(find.text('Sin entregas por ahora'), findsOneWidget);
  });

  testWidgets('error inicial ofrece Reintentar', (tester) async {
    repository.board = const Failed(
      NetworkFailure('', code: MessageCode.network),
    );
    await pump(tester);
    expect(find.text('Reintentar'), findsOneWidget);

    repository.board = Success(DeliveriesBoard(disponibles: [_available()]));
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delivery_available_1')), findsOneWidget);
  });

  testWidgets('sin conexión al recargar conserva la lista con un aviso', (
    tester,
  ) async {
    repository.board = Success(DeliveriesBoard(disponibles: [_available()]));
    await pump(tester);

    repository.board = const Failed(
      NetworkFailure('', code: MessageCode.network),
    );
    await vm.load();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('deliveries_offline_banner')), findsOneWidget);
    expect(find.byKey(const Key('delivery_available_1')), findsOneWidget);
  });

  testWidgets('disponible oculta dirección/teléfono y tomar 409 avisa', (
    tester,
  ) async {
    repository.board = Success(
      DeliveriesBoard(disponibles: [_available(id: 1)]),
    );
    await pump(tester);

    expect(find.text('Disponibles'), findsOneWidget);
    expect(find.text('Pedido #1'), findsOneWidget);
    expect(find.text('Listo hace 7 min'), findsOneWidget);
    expect(find.text('2 × Seco de pollo'), findsOneWidget);
    expect(find.text('Verás la dirección al tomarlo'), findsOneWidget);
    expect(find.text('Cobrar en efectivo: \$8.50'), findsOneWidget);

    repository
      ..takeResult = const Failed(
        ServerFailure('Ya lo tomó otro repartidor', statusCode: 409),
      )
      ..board = const Success(DeliveriesBoard());
    await tester.tap(find.byKey(const Key('delivery_take_1')));
    await tester.pumpAndSettle();

    expect(find.text('Ya lo tomó otro repartidor'), findsOneWidget);
    expect(find.byKey(const Key('delivery_available_1')), findsNothing);
  });

  testWidgets('mía muestra dirección, Cómo llegar, Llamar, notas y confirmar '
      'Salir a entregar', (tester) async {
    repository.board = Success(
      DeliveriesBoard(mias: [_mine(id: 2, estado: DeliveryStatus.listo)]),
    );
    await pump(tester);

    expect(find.text('Mis entregas'), findsOneWidget);
    expect(find.text('María Mera'), findsOneWidget);
    expect(find.text('Calle Bolívar 456'), findsOneWidget);
    expect(find.text('Casa blanca con reja negra'), findsOneWidget);
    expect(find.text('Nota: sin cebolla'), findsOneWidget);
    expect(find.byKey(const Key('delivery_cash_due_2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('delivery_directions_2')));
    await tester.pumpAndSettle();
    expect(launchedUris, isNotEmpty);

    await tester.tap(find.byKey(const Key('delivery_call_2')));
    await tester.pumpAndSettle();
    expect(launchedUris.last, Uri(scheme: 'tel', path: '0987654321'));

    // Salir a entregar pide confirmación.
    await tester.tap(find.byKey(const Key('delivery_start_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delivery_start_cancel')));
    await tester.pumpAndSettle();
    expect(repository.onTheWayIds, isEmpty);

    await tester.tap(find.byKey(const Key('delivery_start_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delivery_start_confirm')));
    await tester.pumpAndSettle();
    expect(repository.onTheWayIds, [2]);
  });

  testWidgets('sin teléfono oculta el botón Llamar', (tester) async {
    repository.board = Success(
      DeliveriesBoard(mias: [_mine(id: 2, phone: null)]),
    );
    await pump(tester);
    expect(find.byKey(const Key('delivery_call_2')), findsNothing);
    expect(find.byKey(const Key('delivery_directions_2')), findsOneWidget);
  });

  testWidgets(
    'entregar sin pagar exige casilla de efectivo y envía cobro_efectivo: true',
    (tester) async {
      repository.board = Success(
        DeliveriesBoard(mias: [_mine(id: 2, pagado: false)]),
      );
      await pump(tester);

      await tester.tap(find.byKey(const Key('delivery_complete_2')));
      await tester.pumpAndSettle();

      expect(find.text('Recibí \$12.50 en efectivo'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('pickup_code_field')),
        '4821',
      );
      // Sin marcar la casilla, Confirmar está deshabilitado.
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('pickup_code_confirm')))
            .onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const Key('pickup_code_cash_checkbox')));
      await tester.pumpAndSettle();

      repository.board = const Success(DeliveriesBoard());
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(repository.completedCalls.single, (2, '4821', true));
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Entrega registrada'), findsOneWidget);
    },
  );

  testWidgets('entregar ya pagado no pide casilla ni envía cobro_efectivo', (
    tester,
  ) async {
    repository.board = Success(
      DeliveriesBoard(mias: [_mine(id: 2, pagado: true)]),
    );
    await pump(tester);

    await tester.tap(find.byKey(const Key('delivery_complete_2')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pickup_code_cash_checkbox')), findsNothing);
    await tester.enterText(find.byKey(const Key('pickup_code_field')), '4821');
    repository.board = const Success(DeliveriesBoard());
    await tester.tap(find.byKey(const Key('pickup_code_confirm')));
    await tester.pumpAndSettle();

    expect(repository.completedCalls.single, (2, '4821', false));
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets(
    'código incorrecto mantiene el diálogo; 429 pasa a mensaje de bloqueo',
    (tester) async {
      repository.board = Success(
        DeliveriesBoard(mias: [_mine(id: 2, pagado: true)]),
      );
      await pump(tester);

      repository.completeResult = const Failed(
        ServerFailure('El código de retiro no coincide', statusCode: 400),
      );
      await tester.tap(find.byKey(const Key('delivery_complete_2')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('pickup_code_field')),
        '0000',
      );
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_field')), findsOneWidget);
      expect(find.text('El código de retiro no coincide'), findsOneWidget);

      // 429 bloquea sin opción de bypass para el repartidor.
      repository.completeResult = const Failed(
        ServerFailure('Demasiados intentos', statusCode: 429),
      );
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_field')), findsNothing);
      expect(
        find.text('Pide a un administrador que cierre esta entrega'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('pickup_code_skip')), findsNothing);
    },
  );

  testWidgets(
    '409 ya_pagado quita la casilla y permite reintentar sin cobrar',
    (tester) async {
      repository.board = Success(
        DeliveriesBoard(mias: [_mine(id: 2, pagado: false)]),
      );
      await pump(tester);

      repository
        ..completeResult = const Failed(
          ServerFailure('Ya pagado', statusCode: 409, apiCode: 'ya_pagado'),
        )
        ..board = Success(DeliveriesBoard(mias: [_mine(id: 2, pagado: true)]));

      await tester.tap(find.byKey(const Key('delivery_complete_2')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('pickup_code_field')),
        '4821',
      );
      await tester.tap(find.byKey(const Key('pickup_code_cash_checkbox')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_cash_checkbox')), findsNothing);
      expect(
        find.byKey(const Key('pickup_code_status_notice')),
        findsOneWidget,
      );

      repository
        ..completeResult = const Success(null)
        ..board = const Success(DeliveriesBoard());
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(repository.completedCalls.last, (2, '4821', false));
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets('409 cobro_requerido muestra la casilla obligatoria', (
    tester,
  ) async {
    repository.board = Success(
      DeliveriesBoard(mias: [_mine(id: 2, pagado: true)]),
    );
    await pump(tester);

    repository
      ..completeResult = const Failed(
        ServerFailure(
          'Cobro requerido',
          statusCode: 409,
          apiCode: 'cobro_requerido',
        ),
      )
      ..board = Success(DeliveriesBoard(mias: [_mine(id: 2, pagado: false)]));

    await tester.tap(find.byKey(const Key('delivery_complete_2')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pickup_code_field')), '4821');
    await tester.tap(find.byKey(const Key('pickup_code_confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pickup_code_cash_checkbox')), findsOneWidget);
    expect(find.byKey(const Key('pickup_code_status_notice')), findsOneWidget);

    await tester.tap(find.byKey(const Key('pickup_code_cash_checkbox')));
    await tester.pumpAndSettle();
    repository
      ..completeResult = const Success(null)
      ..board = const Success(DeliveriesBoard());
    await tester.tap(find.byKey(const Key('pickup_code_confirm')));
    await tester.pumpAndSettle();

    expect(repository.completedCalls.last, (2, '4821', true));
    expect(find.byType(AlertDialog), findsNothing);
  });
}
