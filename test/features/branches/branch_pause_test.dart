import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/utils/ecuador_time.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_pause_notice.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_card.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_floating_card.dart';

import '../../helpers/branch_fixtures.dart';

final _now = DateTime(2026, 12, 8, 13);
String _hhmm(DateTime moment) {
  final shown = inEcuador(moment);
  return '${shown.hour}:${shown.minute.toString().padLeft(2, '0')}';
}

final _until = DateTime(2026, 12, 8, 13, 40);

Map<String, dynamic> _json({Object? hasta, Object? motivo}) => {
  'id': 1,
  'nombre': 'Principal',
  'direccion': 'Campus',
  'abierta': true,
  'restaurante': {'id': 1, 'nombre': 'Sabor Politécnico'},
  'pausada_hasta': ?hasta,
  'motivo_pausa': ?motivo,
};

Branch _paused({String? reason}) => Branch(
  id: principal.id,
  nombre: principal.nombre,
  direccion: principal.direccion,
  restauranteId: principal.restauranteId,
  restauranteNombre: principal.restauranteNombre,
  abierta: true,
  pausadaHasta: _until,
  motivoPausa: reason,
);

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('datos', () {
    test('lee pausada_hasta y motivo_pausa', () {
      final branch = BranchModel.fromJson(
        _json(hasta: '2026-12-08T18:40:00.000Z', motivo: ' Falta de gas '),
      );

      expect(branch.pausadaHasta, DateTime.utc(2026, 12, 8, 18, 40).toLocal());
      expect(branch.motivoPausa, 'Falta de gas');
    });

    test('sin pausa, o con valores raros, es «sin pausa»', () {
      expect(BranchModel.fromJson(_json()).pausadaHasta, isNull);
      expect(BranchModel.fromJson(_json(hasta: null)).pausadaHasta, isNull);
      expect(BranchModel.fromJson(_json(hasta: 'pronto')).pausadaHasta, isNull);
      expect(BranchModel.fromJson(_json(hasta: 5)).pausadaHasta, isNull);
      expect(BranchModel.fromJson(_json(motivo: '  ')).motivoPausa, isNull);
    });

    test('una pausa que ya pasó no cuenta', () {
      final branch = _paused();
      expect(branch.isPausedAt(_now), isTrue);
      expect(branch.isPausedAt(_until), isFalse);
      expect(branch.isPausedAt(DateTime(2026, 12, 8, 14)), isFalse);
      expect(principal.isPausedAt(_now), isFalse);
    });
  });

  group('avisos', () {
    testWidgets('la tarjeta de la lista dice hasta cuándo no recibe pedidos', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          LocationCard(
            branch: _paused(reason: 'Falta de gas'),
            focused: false,
            isNearest: false,
            now: _now,
            onTap: () {},
            onChoose: () {},
            onDirections: () {},
          ),
        ),
      );

      expect(
        find.text(
          'No recibe pedidos hasta las ${_hhmm(_until)} · Falta de gas',
        ),
        findsOneWidget,
      );
      expect(find.byKey(Key('branch_pause_${principal.id}')), findsOneWidget);
    });

    testWidgets('la tarjeta flotante también', (tester) async {
      await tester.pumpWidget(
        _app(
          LocationFloatingCard(
            branch: _paused(),
            isNearest: false,
            now: _now,
            onChoose: () {},
            onDirections: () {},
            onClose: () {},
          ),
        ),
      );

      expect(
        find.text('No recibe pedidos hasta las ${_hhmm(_until)}'),
        findsOneWidget,
      );
    });

    testWidgets('sin pausa, o con la pausa vencida, no hay aviso', (
      tester,
    ) async {
      Future<void> pump(Branch branch, DateTime now) => tester.pumpWidget(
        _app(
          LocationCard(
            branch: branch,
            focused: false,
            isNearest: false,
            now: now,
            onTap: () {},
            onChoose: () {},
            onDirections: () {},
          ),
        ),
      );

      await pump(principal, _now);
      expect(find.textContaining('No recibe pedidos'), findsNothing);

      await pump(_paused(), DateTime(2026, 12, 8, 14));
      expect(find.textContaining('No recibe pedidos'), findsNothing);
    });

    testWidgets('el aviso del menú usa el mismo texto', (tester) async {
      String? text;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              text = branchPauseText(context, _paused(reason: 'Gas'), _now);
              return Text(
                branchPauseText(context, principal, _now) ?? 'sin aviso',
              );
            },
          ),
        ),
      );

      expect(text, 'No recibe pedidos hasta las ${_hhmm(_until)} · Gas');
      expect(find.text('sin aviso'), findsOneWidget);
    });
  });
}
