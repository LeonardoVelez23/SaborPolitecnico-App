import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/take_order_product.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_menu_source.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_take_order_menu_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/place_table_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/take_order_view.dart';

import '../../helpers/staff_fixtures.dart';

class _Menu implements StaffMenuSource {
  @override
  Future<Result<List<TakeOrderProduct>>> load(int sucursalId) async =>
      const Success([
        TakeOrderProduct(
          id: 7,
          nombre: 'Seco de pollo',
          precio: 3.5,
          stock: 5,
          categoria: 'Almuerzos',
        ),
      ]);
}

/// Igual que el botón atrás del sistema: respeta el PopScope.
Future<void> back(WidgetTester tester) async {
  await Navigator.of(tester.element(find.byType(TakeOrderView))).maybePop();
}

void main() {
  Future<void> pump(WidgetTester tester) async {
    final vm = TakeOrderViewModel(
      GetTakeOrderMenuUseCase(_Menu()),
      PlaceTableOrderUseCase(FakeStaffRepository()),
      sucursalId: 1,
      tableId: 4,
    );
    addTearDown(vm.close);
    await vm.load();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BlocProvider.value(
                      value: vm,
                      child: TakeOrderView(
                        tableName: 'Mesa 4',
                        onPlaced: () {},
                      ),
                    ),
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('sin productos se sale sin preguntar', (tester) async {
    await pump(tester);
    await back(tester);
    await tester.pumpAndSettle();
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('con una ronda cargada, salir pide confirmación', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('take_add_7')));
    await tester.pump();

    await back(tester);
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin enviar la ronda?'), findsOneWidget);

    // "Seguir aquí" conserva la ronda.
    await tester.tap(find.text('Seguir aquí'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('take_qty_7')), findsOneWidget);

    await back(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('take_order_leave')));
    await tester.pumpAndSettle();
    expect(find.text('abrir'), findsOneWidget);
  });
}
