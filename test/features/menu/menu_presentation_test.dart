import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/menu.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/views/menu_view.dart';

import '../../helpers/menu_fixtures.dart';

class _MockGetMenu extends Mock implements GetMenuUseCase {}

final _menu = Menu(
  categories: const [almuerzos, bebidas],
  products: [
    product(id: 1, nombre: 'Bandeja paisa', precio: 4.5),
    product(id: 2, nombre: 'Jugo de naranja', categoriaId: 2, precio: 1.25),
    product(id: 3, nombre: 'Seco de pollo', stock: 0),
  ],
);

void main() {
  late _MockGetMenu getMenu;

  setUp(() => getMenu = _MockGetMenu());

  void stubMenu(Result<Menu> result) =>
      when(() => getMenu(1)).thenAnswer((_) async => result);

  group('MenuViewModel', () {
    blocTest<MenuViewModel, MenuState>(
      'carga el menú',
      setUp: () => stubMenu(Success(_menu)),
      build: () => MenuViewModel(getMenu),
      act: (vm) => vm.showBranch(1),
      expect: () => [
        const MenuState(),
        MenuState(
          status: MenuStatus.ready,
          categories: _menu.categories,
          products: _menu.products,
        ),
      ],
    );

    blocTest<MenuViewModel, MenuState>(
      'filtra por categoría',
      setUp: () => stubMenu(Success(_menu)),
      build: () => MenuViewModel(getMenu),
      act: (vm) async {
        await vm.showBranch(1);
        vm.selectCategory(bebidas.id);
      },
      verify: (vm) => expect(vm.state.visibleProducts.map((p) => p.nombre), [
        'Jugo de naranja',
      ]),
    );

    blocTest<MenuViewModel, MenuState>(
      'sin datos, un error deja la pantalla de error',
      setUp: () => stubMenu(const Failed(NetworkFailure('Sin conexión'))),
      build: () => MenuViewModel(getMenu),
      act: (vm) => vm.showBranch(1),
      expect: () => [
        const MenuState(),
        const MenuState(
          status: MenuStatus.failure,
          error: NetworkFailure('Sin conexión'),
        ),
      ],
    );

    test('con datos, un error al actualizar conserva el menú', () async {
      stubMenu(Success(_menu));
      final vm = MenuViewModel(getMenu);
      await vm.showBranch(1);
      stubMenu(const Failed(NetworkFailure('Sin conexión')));

      await vm.load();

      expect(vm.state.status, MenuStatus.ready);
      expect(vm.state.products, _menu.products);
      expect(vm.state.error, const NetworkFailure('Sin conexión'));
      await vm.close();
    });
  });

  test('al cambiar de sucursal pide su menú y descarta el filtro', () async {
    stubMenu(Success(_menu));
    when(() => getMenu(2)).thenAnswer(
      (_) async => Success(
        Menu(categories: const [bebidas], products: [_menu.products[1]]),
      ),
    );
    final vm = MenuViewModel(getMenu);
    await vm.showBranch(1);
    vm.selectCategory(almuerzos.id);
    await vm.showBranch(2);

    expect(vm.state.selectedCategoryId, isNull);
    expect(vm.state.products.map((p) => p.nombre), ['Jugo de naranja']);
    verify(() => getMenu(2)).called(1);
    await vm.close();
  });

  group('MenuView', () {
    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: BlocProvider(
            create: (_) => MenuViewModel(getMenu)..showBranch(1),
            child: const MenuView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('muestra productos, precio y agotados; filtra con chips', (
      tester,
    ) async {
      stubMenu(Success(_menu));
      await pump(tester);

      expect(find.text('Bandeja paisa'), findsOneWidget);
      expect(find.text(r'$4.50'), findsOneWidget);
      expect(find.text('Agotado'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Bebidas'));
      await tester.pumpAndSettle();

      expect(find.text('Jugo de naranja'), findsOneWidget);
      expect(find.text('Bandeja paisa'), findsNothing);
    });

    testWidgets('error con botón de reintentar', (tester) async {
      stubMenu(const Failed(NetworkFailure('Sin conexión')));
      await pump(tester);

      expect(find.text('Sin conexión'), findsOneWidget);

      stubMenu(Success(_menu));
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Bandeja paisa'), findsOneWidget);
    });

    testWidgets('categoría sin productos: mensaje y Ver todos (UX-08)', (
      tester,
    ) async {
      stubMenu(
        Success(
          Menu(
            categories: const [almuerzos, bebidas],
            products: [_menu.products.first],
          ),
        ),
      );
      await pump(tester);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Bebidas'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('menu_category_empty')), findsOneWidget);

      await tester.tap(find.text('Ver todos'));
      await tester.pumpAndSettle();
      expect(find.text('Bandeja paisa'), findsOneWidget);
    });

    testWidgets('agotado: el texto no se atenúa con Opacity (contraste)', (
      tester,
    ) async {
      stubMenu(Success(_menu));
      await pump(tester);

      expect(
        find.ancestor(
          of: find.text('Seco de pollo'),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
    });
  });
}
