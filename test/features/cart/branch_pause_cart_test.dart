import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/utils/ecuador_time.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/cart_sync_usecases.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/views/cart_view.dart';

const _almuerzo = CartProduct(
  id: 1,
  nombre: 'Almuerzo',
  precio: 2.5,
  stock: 10,
  sucursalId: 1,
);

final _now = DateTime(2026, 12, 8, 12, 30);
String _hhmm(DateTime moment) {
  final shown = inEcuador(moment);
  return '${shown.hour}:${shown.minute.toString().padLeft(2, '0')}';
}

final _pausedUntil = DateTime(2026, 12, 8, 13, 40);

class _MockRepository extends Mock implements CartRepository {}

class _MockLoad extends Mock implements LoadCartUseCase {}

class _MockSave extends Mock implements SaveCartUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(const Cart());
    registerFallbackValue(OrderMode.enLinea);
  });

  group('reglas de la hora de retiro con pausa (RF-100)', () {
    final paused = PickupInfo(pausedUntil: _pausedUntil);

    test('una pausa que ya pasó no cuenta', () {
      expect(paused.isPausedAt(_now), isTrue);
      expect(paused.isPausedAt(_pausedUntil), isFalse);
      expect(const PickupInfo().isPausedAt(_now), isFalse);
      expect(paused.canAsapAt(_now), isFalse);
      expect(const PickupInfo().canAsapAt(_now), isTrue);
      expect(const PickupInfo(isOpenNow: false).canAsapAt(_now), isFalse);
    });

    test('«lo antes posible» no vale durante la pausa', () {
      expect(
        PickupRules.validate(null, now: _now, info: paused),
        MessageCode.pickupBranchPaused,
      );
      expect(
        PickupRules.validate(null, now: _pausedUntil, info: paused),
        isNull,
      );
    });

    test('cerrado manda sobre la pausa', () {
      expect(
        PickupRules.validate(
          null,
          now: _now,
          info: PickupInfo(isOpenNow: false, pausedUntil: _pausedUntil),
        ),
        MessageCode.pickupClosedNow,
      );
    });

    test('un retiro programado después de la pausa se acepta', () {
      expect(
        PickupRules.validate(
          DateTime(2026, 12, 8, 13, 45),
          now: _now,
          info: paused,
        ),
        isNull,
      );
    });

    test('uno que cae dentro de la pausa se rechaza', () {
      expect(
        PickupRules.validate(
          DateTime(2026, 12, 8, 13, 30),
          now: _now,
          info: paused,
        ),
        MessageCode.pickupBeforePauseEnds,
      );
      expect(
        PickupRules.validate(_pausedUntil, now: _now, info: paused),
        MessageCode.pickupBeforePauseEnds,
      );
    });

    test('sugiere la primera hora de 5 min posterior al fin de la pausa', () {
      expect(paused.suggestedPickup(_now), DateTime(2026, 12, 8, 13, 45));
      expect(
        PickupInfo(
          pausedUntil: DateTime(2026, 12, 8, 13, 45),
        ).suggestedPickup(_now),
        DateTime(2026, 12, 8, 13, 50),
      );
      // Una pausa corta respeta la anticipación mínima.
      expect(
        PickupInfo(
          pausedUntil: DateTime(2026, 12, 8, 12, 35),
        ).suggestedPickup(_now),
        DateTime(2026, 12, 8, 12, 45),
      );
      expect(const PickupInfo().suggestedPickup(_now), isNull);
      expect(paused.suggestedPickup(_pausedUntil), isNull);
    });
  });

  group('CartView con el local en pausa', () {
    late _MockRepository repository;
    late CartViewModel viewModel;
    late List<DateTime?> picks;
    DateTime? picked;

    setUp(() {
      repository = _MockRepository();
      picks = [];
      picked = DateTime(2026, 12, 8, 13, 45);
      final load = _MockLoad();
      final save = _MockSave();
      when(load.call).thenAnswer((_) async => const Success(Cart()));
      when(() => save(any())).thenAnswer((_) async => const Success(null));
      when(
        () => repository.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
        ),
      ).thenAnswer((_) async => const Success(PlacedOrder(id: 8, total: 2.5)));
      viewModel = CartViewModel(
        PlaceOrderUseCase(repository),
        load,
        save,
        saveDelay: Duration.zero,
        clock: () => _now,
      )..add(_almuerzo);
    });

    tearDown(() => viewModel.close());

    Future<void> pump(WidgetTester tester, {PickupInfo? info}) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => CartView(
              pickupInfoOf: (_) =>
                  info ?? PickupInfo(pausedUntil: _pausedUntil),
              clock: () => _now,
              pickPickup: (_, _, initial) async {
                picks.add(initial);
                return picked;
              },
            ),
          ),
          GoRoute(
            path: '/pedidos/:id',
            builder: (_, _) => const Scaffold(body: Text('detalle')),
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

    Future<void> placeOrder(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(const Key('cart_place_order')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cart_place_order')));
      await tester.pumpAndSettle();
    }

    testWidgets('«Lo antes posible» se deshabilita y se sugiere programar', (
      tester,
    ) async {
      await pump(tester);

      final options = tester.widget<SegmentedButton<bool>>(
        find.byKey(const Key('cart_pickup_options')),
      );
      expect(options.segments.first.enabled, isFalse);
      expect(options.selected, isEmpty);
      expect(
        find.text(
          'Este local no recibe pedidos hasta las ${_hhmm(_pausedUntil)}. '
          'Programa tu retiro después de la pausa.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('al programar, el selector arranca después de la pausa', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.text('Programar'));
      await tester.pumpAndSettle();

      expect(picks.single, DateTime(2026, 12, 8, 13, 45));
      expect(viewModel.state.pickupAt, picked);
      expect(find.byKey(const Key('cart_pickup_problem')), findsNothing);
    });

    testWidgets('pedir sin programar no llega al servidor y lo explica', (
      tester,
    ) async {
      await pump(tester);

      await placeOrder(tester);

      expect(
        find.text(
          'El local pausó los pedidos por ahora. Programa una hora de retiro '
          'después de la pausa.',
        ),
        findsOneWidget,
      );
      verifyNever(
        () => repository.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
        ),
      );
    });

    testWidgets('programado después de la pausa sí se envía', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Programar'));
      await tester.pumpAndSettle();

      await placeOrder(tester);

      verify(
        () => repository.placeOrder(any(), OrderMode.enLinea, pickupAt: picked),
      ).called(1);
    });

    testWidgets('una hora dentro de la pausa se marca en rojo', (tester) async {
      picked = DateTime(2026, 12, 8, 13, 30);
      await pump(tester);
      await tester.tap(find.text('Programar'));
      await tester.pumpAndSettle();

      expect(
        find.text('Elige una hora posterior al fin de la pausa.'),
        findsOneWidget,
      );
    });

    testWidgets('el 409 sucursal_pausada del servidor se muestra tal cual', (
      tester,
    ) async {
      when(
        () => repository.placeOrder(
          any(),
          any(),
          pickupAt: any(named: 'pickupAt'),
        ),
      ).thenAnswer(
        (_) async => Failed(
          ServerFailure(
            'Principal no recibe pedidos hasta las ${_hhmm(_pausedUntil)}',
            statusCode: 409,
          ),
        ),
      );
      // La app aún no sabía de la pausa: el servidor la rechaza.
      await pump(tester, info: const PickupInfo());

      await placeOrder(tester);

      expect(
        find.text(
          'Principal no recibe pedidos hasta las ${_hhmm(_pausedUntil)}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('sin pausa todo sigue igual', (tester) async {
      await pump(tester, info: const PickupInfo());

      final options = tester.widget<SegmentedButton<bool>>(
        find.byKey(const Key('cart_pickup_options')),
      );
      expect(options.segments.first.enabled, isTrue);
      expect(options.selected, {false});
    });
  });
}
