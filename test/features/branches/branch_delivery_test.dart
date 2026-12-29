import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_delivery.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/branches_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_card.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_floating_card.dart';

import '../../helpers/branch_fixtures.dart';

Map<String, dynamic> _branchJson({Object? envio}) => {
  'id': 1,
  'nombre': 'Principal',
  'direccion': 'Av. Bolívar 123',
  'abierta': true,
  'restaurante': {'id': 1, 'nombre': 'Sabor Politécnico'},
  'envio': envio,
};

const _conEnvio = Branch(
  id: 1,
  nombre: 'Principal',
  direccion: 'Av. Bolívar 123',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  envio: BranchDelivery(radioKm: 5.5, costo: 1.5, minimo: 6, minutosExtra: 15),
);

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  home: Scaffold(body: child),
);

void main() {
  group('BranchModel.envio', () {
    test('lee envio cuando la sucursal tiene envíos activos', () {
      final branch = BranchModel.fromJson(
        _branchJson(
          envio: {
            'radio_km': '5.50',
            'costo': '1.50',
            'minimo': 6,
            'minutos_extra': 15,
          },
        ),
      );

      expect(branch.hasDelivery, isTrue);
      expect(
        branch.envio,
        const BranchDelivery(
          radioKm: 5.5,
          costo: 1.5,
          minimo: 6,
          minutosExtra: 15,
        ),
      );
    });

    test('es null cuando envio viene null, ausente o incompleto', () {
      expect(BranchModel.fromJson(_branchJson()).envio, isNull);
      expect(BranchModel.fromJson(_branchJson()).hasDelivery, isFalse);
      expect(
        BranchModel.fromJson(
          _branchJson(envio: {'radio_km': 0, 'costo': 1}),
        ).envio,
        isNull,
      );
    });
  });

  group('etiqueta «Envío a domicilio: \$X»', () {
    testWidgets('aparece en LocationCard solo cuando la sucursal tiene envio', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              LocationCard(
                branch: _conEnvio,
                focused: false,
                isNearest: false,
                onTap: () {},
                onChoose: () {},
                onDirections: () {},
              ),
              LocationCard(
                branch: norte,
                focused: false,
                isNearest: false,
                onTap: () {},
                onChoose: () {},
                onDirections: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Envío a domicilio: \$1.50'), findsOneWidget);
      expect(find.byKey(const Key('branch_delivery_1')), findsOneWidget);
      expect(find.byKey(const Key('branch_delivery_2')), findsNothing);
    });

    testWidgets('aparece en LocationFloatingCard', (tester) async {
      await tester.pumpWidget(
        _app(
          LocationFloatingCard(
            branch: _conEnvio,
            isNearest: false,
            onChoose: () {},
            onDirections: () {},
            onClose: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Envío a domicilio: \$1.50'), findsOneWidget);
    });

    testWidgets('aparece en BranchesView', (tester) async {
      final repo = FakeBranchesRepository(branches: [_conEnvio, norte]);
      final (load, save) = branchUseCases(repo);
      final vm = BranchViewModel(load, save);
      addTearDown(vm.close);
      await vm.load();

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: BlocProvider.value(
            value: vm,
            child: BranchesView(onSelected: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Envío a domicilio: \$1.50'), findsOneWidget);
    });
  });
}
