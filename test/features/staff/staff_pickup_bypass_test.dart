import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/ecuador_time.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/data/models/staff_models.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/change_order_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/charge_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_staff_orders_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_queue_views.dart';
import 'package:sabor_politecnico/shared/widgets/clock_time.dart';

import '../../helpers/staff_fixtures.dart';

Map<String, dynamic> _json({Object? requiere, Object? bloqueado}) => {
  'id': 7,
  'fecha': '2026-11-24',
  'hora': '12:00:00',
  'modalidad': 'en línea',
  'estado': 'listo',
  'valor_total': '5.00',
  'requiere_codigo': ?requiere,
  'codigo_bloqueado': ?bloqueado,
  'detalles': const [],
};

void main() {
  group('datos', () {
    test('sin los campos nuevos, requiere código si es en línea', () {
      final order = StaffOrderModel.fromJson(_json());
      expect(order.requiereCodigo, isNull);
      expect(order.needsPickupCode, isTrue);
      expect(order.codigoBloqueado, isFalse);
    });

    test('lee requiere_codigo y codigo_bloqueado', () {
      final off = StaffOrderModel.fromJson(
        _json(requiere: false, bloqueado: true),
      );
      expect(off.needsPickupCode, isFalse);
      expect(off.codigoBloqueado, isTrue);
      expect(
        StaffOrderModel.fromJson(_json(requiere: true)).needsPickupCode,
        isTrue,
      );
    });
  });

  group('reglas', () {
    final online = staffOrder(estado: StaffOrderStatus.listo, enLinea: true);
    final noCode = staffOrder(
      estado: StaffOrderStatus.listo,
      enLinea: true,
      requiereCodigo: false,
    );

    test('requiere_codigo falso entrega directo', () {
      expect(
        StaffRules.requiresPickupCode(noCode, StaffOrderStatus.entregado),
        isFalse,
      );
      expect(
        StaffRules.requiresPickupCode(online, StaffOrderStatus.entregado),
        isTrue,
      );
    });

    test('entrega sin código envía entrega_sin_codigo y no el código', () {
      final update = StaffRules.changesFor(
        online,
        StaffOrderStatus.entregado,
        actorOf(StaffRole.admin),
        pickupCode: '1234',
        withoutCode: true,
      );
      expect(update.entregaSinCodigo, isTrue);
      expect(update.codigoRetiro, isNull);
      expect(update.estado, StaffOrderStatus.entregado);
    });

    test('solo el admin de sucursal entrega sin código', () {
      expect(StaffRole.admin.canDeliverWithoutCode, isTrue);
      for (final role in StaffRole.values.where((r) => r != StaffRole.admin)) {
        expect(role.canDeliverWithoutCode, isFalse, reason: '$role');
      }
    });

    test('el caso de uso lo rechaza a otros roles', () async {
      final repository = FakeStaffRepository();
      final result = await ChangeOrderStatusUseCase(repository)(
        online,
        StaffOrderStatus.entregado,
        actorOf(StaffRole.cajero),
        withoutCode: true,
      );
      expect(result, isA<Failed<void>>());
      expect(repository.updates, isEmpty);
    });
  });

  group('diálogo', () {
    late FakeStaffRepository repository;
    late StaffOrdersViewModel vm;

    Future<void> pump(
      WidgetTester tester,
      StaffRole role,
      List<StaffOrder> orders,
    ) async {
      repository = FakeStaffRepository()..orders = Success(orders);
      vm = StaffOrdersViewModel(
        GetStaffOrdersUseCase(repository),
        ChangeOrderStatusUseCase(repository),
        ChargeOrderUseCase(repository),
        actorOf(role),
        refreshInterval: Duration.zero,
        now: () => staffBase,
      );
      addTearDown(vm.close);
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 2400);
      addTearDown(tester.view.reset);
      await vm.load();
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [BlocProvider<StaffOrdersViewModel>.value(value: vm)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: const StaffBoardView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('sin requiere_codigo no pide código', (tester) async {
      await pump(tester, StaffRole.cajero, [
        staffOrder(
          id: 5,
          estado: StaffOrderStatus.listo,
          enLinea: true,
          requiereCodigo: false,
        ),
      ]);
      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_field')), findsNothing);
      expect(repository.updates.single.$2.estado, StaffOrderStatus.entregado);
    });

    testWidgets('bloqueado: el admin entrega sin código tras confirmar', (
      tester,
    ) async {
      await pump(tester, StaffRole.admin, [
        staffOrder(
          id: 5,
          estado: StaffOrderStatus.listo,
          enLinea: true,
          codigoBloqueado: true,
        ),
      ]);
      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_field')), findsNothing);
      await tester.tap(find.text('Entregar sin código'));
      await tester.pumpAndSettle();
      // Primero pide confirmar; todavía no envía nada.
      expect(
        find.text('Confirma que verificaste el pedido con el cliente'),
        findsOneWidget,
      );
      expect(repository.updates, isEmpty);

      await tester.tap(find.byKey(const Key('pickup_code_skip_accept')));
      await tester.pumpAndSettle();

      final update = repository.updates.single.$2;
      expect(update.entregaSinCodigo, isTrue);
      expect(update.codigoRetiro, isNull);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('bloqueado: otro rol solo ve el aviso', (tester) async {
      await pump(tester, StaffRole.cajero, [
        staffOrder(
          id: 5,
          estado: StaffOrderStatus.listo,
          enLinea: true,
          codigoBloqueado: true,
        ),
      ]);
      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();

      expect(
        find.text('Pide a un administrador que entregue este pedido'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('pickup_code_skip')), findsNothing);
      expect(repository.updates, isEmpty);
    });

    testWidgets('429 al intentar: el admin pasa a «Entregar sin código»', (
      tester,
    ) async {
      await pump(tester, StaffRole.admin, [
        staffOrder(id: 5, estado: StaffOrderStatus.listo, enLinea: true),
      ]);
      repository.action = const Failed(
        ServerFailure('Demasiados intentos', statusCode: 429),
      );
      await tester.tap(find.byKey(const Key('advance_5_entregado')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('pickup_code_field')),
        '1111',
      );
      await tester.tap(find.byKey(const Key('pickup_code_confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pickup_code_skip')), findsOneWidget);
      repository.action = const Success(null);
      await tester.tap(find.byKey(const Key('pickup_code_skip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pickup_code_skip_accept')));
      await tester.pumpAndSettle();

      expect(repository.updates.last.$2.entregaSinCodigo, isTrue);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  group('hora de Ecuador', () {
    test('inEcuador resta 5 horas al instante UTC', () {
      final shown = inEcuador(DateTime.utc(2026, 12, 8, 18, 40));
      expect((shown.hour, shown.minute), (13, 40));
      final night = inEcuador(DateTime.utc(2026, 12, 9, 3, 5));
      expect((night.day, night.hour), (8, 22));
    });

    testWidgets('clockTime muestra la hora de Ecuador, no la del teléfono', (
      tester,
    ) async {
      late String text;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: Builder(
            builder: (context) {
              text = clockTime(context, DateTime.utc(2026, 12, 8, 23, 15));
              return const SizedBox();
            },
          ),
        ),
      );
      expect(text, anyOf('18:15', '6:15 PM'));
    });
  });
}
