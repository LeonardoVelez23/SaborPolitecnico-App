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
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_card.dart';
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_grid_card.dart';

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

    group('cuadrícula', () {
      Future<void> pumpSized(
        WidgetTester tester, {
        required Size size,
        double textScale = 1,
        String? notice,
        bool withAction = false,
        bool realAction = false,
      }) async {
        addTearDown(tester.view.reset);
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = size;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: BlocProvider(
              create: (_) => MenuViewModel(getMenu)..showBranch(1),
              child: MenuView(
                notice: notice,
                productAction: realAction
                    ? (p) => p.id == 2
                          // Como el QuantityStepper: − cantidad +.
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  key: const Key('less_2'),
                                  constraints: const BoxConstraints.tightFor(
                                    width: 48,
                                    height: 48,
                                  ),
                                  onPressed: () {},
                                  icon: const Icon(Icons.remove),
                                ),
                                const Text('12'),
                                IconButton(
                                  key: const Key('more_2'),
                                  constraints: const BoxConstraints.tightFor(
                                    width: 48,
                                    height: 48,
                                  ),
                                  onPressed: () {},
                                  icon: const Icon(Icons.add),
                                ),
                              ],
                            )
                          : FilledButton.tonalIcon(
                              key: Key('add_${p.id}'),
                              onPressed: () {},
                              icon: const Icon(Icons.add_shopping_cart),
                              label: const Text('Agregar'),
                            )
                    : withAction
                    ? (p) => FilledButton(
                        key: Key('add_${p.id}'),
                        onPressed: () {},
                        child: const Text('Agregar'),
                      )
                    : null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      double left(WidgetTester tester, int id) =>
          tester.getTopLeft(find.byKey(Key('product_grid_card_$id'))).dx;

      testWidgets('2 columnas en un teléfono de 412 dp', (tester) async {
        stubMenu(Success(_menu));
        await pumpSized(tester, size: const Size(412, 915));

        expect(find.byType(ProductGridCard), findsNWidgets(3));
        expect(find.byType(ProductCard), findsNothing);
        // 1 y 2 en la misma fila; 3 baja a la siguiente, bajo la 1.
        expect(left(tester, 2), greaterThan(left(tester, 1)));
        expect(left(tester, 3), closeTo(left(tester, 1), 0.1));
      });

      testWidgets('4 columnas en tableta', (tester) async {
        stubMenu(Success(_menu));
        await pumpSized(tester, size: const Size(800, 1280));

        final dy = {
          for (final id in [1, 2, 3])
            tester.getTopLeft(find.byKey(Key('product_grid_card_$id'))).dy,
        };
        expect(dy, hasLength(1), reason: 'los 3 en la misma fila');
      });

      testWidgets('pantalla de 360 dp o menos: lista', (tester) async {
        stubMenu(Success(_menu));
        await pumpSized(tester, size: const Size(360, 800));

        expect(find.byType(ProductCard), findsNWidgets(3));
        expect(find.byType(ProductGridCard), findsNothing);
      });

      testWidgets('letra grande (×1,5): lista', (tester) async {
        stubMenu(Success(_menu));
        await pumpSized(tester, size: const Size(412, 915), textScale: 1.5);

        expect(find.byType(ProductCard), findsWidgets);
        expect(find.byType(ProductGridCard), findsNothing);
      });

      testWidgets('letra ×1,3: lista', (tester) async {
        stubMenu(Success(_menu));
        await pumpSized(tester, size: const Size(412, 915), textScale: 1.3);

        expect(find.byType(ProductGridCard), findsNothing);
      });

      for (final width in [412.0, 800.0]) {
        for (final scale in [1.0, 1.2, 1.29]) {
          testWidgets(
            'botón de la tarjeta ≥ 48 dp y sin desbordes ($width dp, ×$scale)',
            (tester) async {
              stubMenu(Success(_menu));
              await pumpSized(
                tester,
                size: Size(width, 1280),
                textScale: scale,
                realAction: true,
              );

              expect(find.byType(ProductGridCard), findsWidgets);
              for (final key in ['add_1', 'less_2', 'more_2']) {
                final size = tester.getSize(find.byKey(Key(key)));
                expect(size.width, greaterThanOrEqualTo(48), reason: key);
                expect(size.height, greaterThanOrEqualTo(48), reason: key);
              }
              expect(tester.takeException(), isNull);
            },
          );
        }
      }

      testWidgets('agotado y sucursal cerrada se dicen en texto', (
        tester,
      ) async {
        stubMenu(Success(_menu));
        await pumpSized(
          tester,
          size: const Size(412, 915),
          notice: 'Esta sucursal está cerrada ahora.',
        );

        expect(find.text('Agotado'), findsOneWidget);
        expect(find.text('Esta sucursal está cerrada ahora.'), findsOneWidget);
      });

      testWidgets('el botón de agregar va en la tarjeta, salvo agotados', (
        tester,
      ) async {
        stubMenu(Success(_menu));
        await pumpSized(tester, size: const Size(412, 915), withAction: true);

        expect(
          find.descendant(
            of: find.byKey(const Key('product_grid_card_1')),
            matching: find.byKey(const Key('add_1')),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('add_3')), findsNothing);
        expect(tester.getSize(find.byKey(const Key('add_1'))).height, 48);
      });

      testWidgets('cada tarjeta se anuncia como nombre, precio y estado', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        stubMenu(Success(_menu));
        await pumpSized(tester, size: const Size(412, 915));

        expect(
          find.bySemanticsLabel(r'Bandeja paisa, $4.50, Disponible'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(r'Seco de pollo, $3.50, Agotado'),
          findsOneWidget,
        );
        handle.dispose();
      });
    });
  });
}
