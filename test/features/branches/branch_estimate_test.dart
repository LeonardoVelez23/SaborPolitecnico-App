import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_card.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_floating_card.dart';

Map<String, dynamic> _json({Object? minutos}) => {
  'id': 1,
  'nombre': 'Principal',
  'direccion': 'Campus',
  'abierta': true,
  'restaurante': {'id': 1, 'nombre': 'Sabor'},
  'tiempo_estimado_min': ?minutos,
};

Branch _branch({int? minutes = 15, bool open = true}) => Branch(
  id: 4,
  nombre: 'Principal',
  direccion: 'Campus',
  restauranteId: 1,
  restauranteNombre: 'Sabor',
  abierta: open,
  estimatedMinutes: minutes,
);

void main() {
  group('datos', () {
    test('lee tiempo_estimado_min como entero', () {
      expect(BranchModel.fromJson(_json(minutos: 15)).estimatedMinutes, 15);
      expect(BranchModel.fromJson(_json(minutos: 12.6)).estimatedMinutes, 13);
      expect(BranchModel.fromJson(_json(minutos: ' 20 ')).estimatedMinutes, 20);
    });

    test('es opcional y descarta valores inválidos', () {
      expect(BranchModel.fromJson(_json()).estimatedMinutes, isNull);
      expect(
        BranchModel.fromJson(_json(minutos: null)).estimatedMinutes,
        isNull,
      );
      expect(BranchModel.fromJson(_json(minutos: 0)).estimatedMinutes, isNull);
      expect(BranchModel.fromJson(_json(minutos: -5)).estimatedMinutes, isNull);
      expect(
        BranchModel.fromJson(_json(minutos: 'pronto')).estimatedMinutes,
        isNull,
      );
    });
  });

  group('tarjetas', () {
    Future<void> pump(WidgetTester tester, Widget card) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        home: Scaffold(body: SingleChildScrollView(child: card)),
      ),
    );

    Widget list(Branch branch) => LocationCard(
      branch: branch,
      focused: false,
      isNearest: false,
      onTap: () {},
      onChoose: () {},
      onDirections: () {},
    );

    Widget floating(Branch branch) => LocationFloatingCard(
      branch: branch,
      isNearest: false,
      onChoose: () {},
      onDirections: () {},
      onClose: () {},
    );

    for (final (name, build) in [
      ('la tarjeta de la lista', list),
      ('la tarjeta flotante', floating),
    ]) {
      testWidgets('$name muestra «~15 min» con semántica si está abierta', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pump(tester, build(_branch()));

        expect(find.text('~15 min'), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp('Tiempo estimado 15 minutos')),
          findsOneWidget,
        );
        semantics.dispose();
      });

      testWidgets('$name no lo muestra si está cerrada o no hay dato', (
        tester,
      ) async {
        await pump(tester, build(_branch(open: false)));
        expect(find.byKey(const Key('branch_estimate_4')), findsNothing);

        await pump(tester, build(_branch(minutes: null)));
        expect(find.byKey(const Key('branch_estimate_4')), findsNothing);
      });
    }
  });
}
