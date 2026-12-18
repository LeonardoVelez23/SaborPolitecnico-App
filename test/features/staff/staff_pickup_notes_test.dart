import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/staff/data/models/staff_models.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_order_card.dart';


StaffOrder _order(
  int id, {
  required DateTime createdAt,
  DateTime? horaRetiro,
  StaffOrderStatus estado = StaffOrderStatus.confirmado,
  List<StaffOrderLine> lines = const [
    StaffOrderLine(nombre: 'Seco de pollo', cantidad: 2),
  ],
}) => StaffOrder(
  id: id,
  createdAt: createdAt,
  estado: estado,
  enLinea: true,
  total: 5,
  lines: lines,
  horaRetiro: horaRetiro,
);

Map<String, dynamic> _json({Object? horaRetiro, Object? nota}) => {
  'id': 7,
  'fecha': '2026-11-24',
  'hora': '12:00:00',
  'modalidad': 'en línea',
  'estado': 'confirmado',
  'valor_total': '5.00',
  'hora_retiro': ?horaRetiro,
  'detalles': [
    {
      'cantidad': 2,
      'nota': ?nota,
      'producto': {'nombre': 'Seco de pollo'},
    },
  ],
};

void main() {
  group('datos', () {
    test('lee la hora de retiro y la nota de cada línea', () {
      final order = StaffOrderModel.fromJson(
        _json(horaRetiro: '2026-11-24T18:30:00.000Z', nota: ' sin cebolla '),
      );

      expect(order.horaRetiro, DateTime.utc(2026, 11, 24, 18, 30).toLocal());
      expect(order.lines.single.nota, 'sin cebolla');
      expect(order.hasNotes, isTrue);
      expect(order.dueAt, order.horaRetiro);
    });

    test('los campos nuevos son opcionales', () {
      final order = StaffOrderModel.fromJson(_json());

      expect(order.horaRetiro, isNull);
      expect(order.lines.single.nota, isNull);
      expect(order.hasNotes, isFalse);
      expect(order.dueAt, order.createdAt);
    });

    test('ignora una hora que no se puede leer y una nota vacía', () {
      final order = StaffOrderModel.fromJson(
        _json(horaRetiro: 'pronto', nota: '  '),
      );

      expect(order.horaRetiro, isNull);
      expect(order.lines.single.nota, isNull);
    });
  });

  group('cola de cocina', () {
    final base = DateTime(2026, 11, 24, 12);

    test('se ordena por COALESCE(hora_retiro, creación)', () {
      final antiguoConRetiroTarde = _order(
        1,
        createdAt: base.subtract(const Duration(hours: 1)),
        horaRetiro: base.add(const Duration(hours: 2)),
      );
      final recienteSinHora = _order(
        2,
        createdAt: base.add(const Duration(minutes: 30)),
      );
      final retiroTemprano = _order(
        3,
        createdAt: base.subtract(const Duration(hours: 2)),
        horaRetiro: base.add(const Duration(hours: 1)),
      );

      final queue = StaffRules.kitchenQueue([
        antiguoConRetiroTarde,
        recienteSinHora,
        retiroTemprano,
      ]);

      expect(queue.map((o) => o.id), [2, 3, 1]);
    });

    test('sin horas de retiro conserva el orden por antigüedad', () {
      final queue = StaffRules.kitchenQueue([
        _order(5, createdAt: base),
        _order(4, createdAt: base.subtract(const Duration(minutes: 10))),
      ]);

      expect(queue.map((o) => o.id), [4, 5]);
    });

    test('con la misma hora de entrega manda la creación y luego el id', () {
      final due = base.add(const Duration(hours: 1));
      final queue = StaffRules.kitchenQueue([
        _order(9, createdAt: base, horaRetiro: due),
        _order(8, createdAt: base, horaRetiro: due),
        _order(
          7,
          createdAt: base.subtract(const Duration(minutes: 5)),
          horaRetiro: due,
        ),
      ]);

      expect(queue.map((o) => o.id), [7, 8, 9]);
    });

    test('solo trae lo que falta preparar', () {
      final queue = StaffRules.kitchenQueue([
        _order(1, createdAt: base, estado: StaffOrderStatus.listo),
        _order(2, createdAt: base, estado: StaffOrderStatus.entregado),
        _order(3, createdAt: base, estado: StaffOrderStatus.solicitado),
      ]);

      expect(queue.map((o) => o.id), [3]);
    });
  });

  group('tarjeta del pedido', () {
    final now = DateTime.utc(2026, 11, 24, 17);

    Future<void> pump(WidgetTester tester, StaffOrder order) =>
        tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: StaffOrderCard(
                  order: order,
                  role: StaffRole.cocinero,
                  now: now,
                  onAdvance: (_) {},
                ),
              ),
            ),
          ),
        );

    testWidgets('destaca la nota con ícono y «Nota: …» para el lector', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        _order(
          1,
          createdAt: now,
          lines: const [
            StaffOrderLine(
              nombre: 'Seco de pollo',
              cantidad: 2,
              nota: 'sin cebolla',
            ),
            StaffOrderLine(nombre: 'Jugo', cantidad: 1),
          ],
        ),
      );

      expect(find.text('2 × Seco de pollo'), findsOneWidget);
      expect(find.text('Nota: sin cebolla'), findsOneWidget);
      expect(find.byIcon(Icons.sticky_note_2_outlined), findsOneWidget);
      // Solo la línea con nota la lleva.
      expect(find.byKey(const Key('staff_note_1')), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Nota: sin cebolla')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('muestra «Retira a las 13:30»', (tester) async {
      await pump(
        tester,
        _order(
          1,
          createdAt: now,
          horaRetiro: DateTime.utc(2026, 11, 24, 18, 30),
        ),
      );

      expect(find.text('Retira a las 13:30'), findsOneWidget);
    });

    testWidgets('si el retiro es otro día, dice cuál', (tester) async {
      await pump(
        tester,
        _order(1, createdAt: now, horaRetiro: DateTime.utc(2026, 11, 25, 13)),
      );

      expect(find.text('Retira 25 nov 2026 a las 8:00'), findsOneWidget);
    });

    testWidgets('sin hora ni nota no aparece nada de eso', (tester) async {
      await pump(tester, _order(1, createdAt: now));

      expect(find.byKey(const Key('staff_pickup')), findsNothing);
      expect(find.byIcon(Icons.sticky_note_2_outlined), findsNothing);
    });
  });
}
