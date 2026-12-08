import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/shell/favorite_actions.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/favorites/favorites_repository_impl.dart';
import 'package:sabor_politecnico/core/favorites/favorites_viewmodel.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/menu.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/views/menu_view.dart';

import '../../helpers/menu_fixtures.dart';

class _MockGetMenu extends Mock implements GetMenuUseCase {}

Widget _menuApp({
  required MenuViewModel menuViewModel,
  required FavoritesViewModel favoritesViewModel,
}) => MaterialApp(
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child!,
  ),
  home: MultiBlocProvider(
    providers: [
      BlocProvider.value(value: menuViewModel),
      BlocProvider.value(value: favoritesViewModel),
    ],
    child: Builder(
      builder: (context) {
        final favoriteIds = context.select<FavoritesViewModel, Set<int>>(
          (vm) => vm.state.productIds,
        );
        return MenuView(
          favoriteProductIds: favoriteIds,
          favoriteAction: (p, {overImage = false}) => ProductFavoriteButton(
            key: Key('product_favorite_${p.id}'),
            productId: p.id,
            elevated: overImage,
          ),
        );
      },
    ),
  ),
);

void main() {
  group('MenuView — buscador y favoritos', () {
    late _MockGetMenu getMenu;
    late MenuViewModel menuVm;
    late FavoritesViewModel favoritesVm;

    final seco = product(
      id: 1,
      nombre: 'Seco de Pollo',
      descripcion: 'Arroz amarillo con maduro',
      categoriaId: almuerzos.id,
    );
    final cafe = product(
      id: 2,
      nombre: 'Café Pasado',
      descripcion: 'Tostado tradicional de Manabí',
      categoriaId: bebidas.id,
    );

    setUp(() async {
      getMenu = _MockGetMenu();
      when(() => getMenu(1)).thenAnswer(
        (_) async => Success(
          Menu(categories: const [almuerzos, bebidas], products: [seco, cafe]),
        ),
      );
      menuVm = MenuViewModel(getMenu);
      await menuVm.showBranch(1);
      favoritesVm = FavoritesViewModel(
        FavoritesRepositoryImpl(MemoryKeyValueStore()),
      );
      await favoritesVm.load();
    });

    tearDown(() async {
      await menuVm.close();
      await favoritesVm.close();
    });

    testWidgets(
      'buscar filtra en vivo, limpiar restaura la lista y sin resultados ofrece Limpiar búsqueda',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          _menuApp(menuViewModel: menuVm, favoritesViewModel: favoritesVm),
        );

        // Etiqueta accesible del buscador y botón limpiar oculto al inicio.
        expect(find.bySemanticsLabel('Buscar en el menú'), findsOneWidget);
        expect(find.byKey(const Key('menu_search_clear')), findsNothing);

        // El buscador aparece arriba de los chips de categoría.
        expect(
          tester.getTopLeft(find.byKey(const Key('menu_search_field'))).dy,
          lessThan(
            tester.getTopLeft(find.byKey(const Key('menu_chip_favorites'))).dy,
          ),
        );

        // Buscar sin tildes filtra «Café Pasado».
        await tester.enterText(
          find.byKey(const Key('menu_search_field')),
          'cafe',
        );
        await tester.pump();

        expect(find.text('Café Pasado'), findsOneWidget);
        expect(find.text('Seco de Pollo'), findsNothing);

        // Botón limpiar tiene objetivo táctil ≥ 48 dp.
        final clearBtn = find.byKey(const Key('menu_search_clear'));
        expect(clearBtn, findsOneWidget);
        expect(tester.getSize(clearBtn).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(clearBtn).height, greaterThanOrEqualTo(48));

        // Tocar limpiar restaura los dos productos.
        await tester.tap(clearBtn);
        await tester.pump();
        expect(find.text('Seco de Pollo'), findsOneWidget);
        expect(find.text('Café Pasado'), findsOneWidget);

        // Texto sin coincidencias muestra «No encontramos «sushi»» y «Limpiar búsqueda».
        await tester.enterText(
          find.byKey(const Key('menu_search_field')),
          'sushi',
        );
        await tester.pump();
        expect(find.byKey(const Key('menu_search_empty')), findsOneWidget);
        expect(find.text('No encontramos «sushi»'), findsOneWidget);
        expect(find.text('Limpiar búsqueda'), findsOneWidget);

        await tester.tap(find.text('Limpiar búsqueda'));
        await tester.pump();
        expect(find.text('Seco de Pollo'), findsOneWidget);
        expect(find.text('Café Pasado'), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets(
      'si la categoría elegida deja 0 resultados pero hay en otras, ofrece Ver en todas las categorías',
      (tester) async {
        await tester.pumpWidget(
          _menuApp(menuViewModel: menuVm, favoritesViewModel: favoritesVm),
        );

        await tester.tap(
          find.byKey(Key('menu_chip_category_${almuerzos.id}')),
        );
        await tester.pump();

        await tester.enterText(
          find.byKey(const Key('menu_search_field')),
          'cafe',
        );
        await tester.pump();

        expect(
          find.byKey(const Key('menu_search_other_categories_empty')),
          findsOneWidget,
        );
        expect(find.text('No encontramos «cafe»'), findsOneWidget);
        expect(find.text('Ver en todas las categorías'), findsOneWidget);

        await tester.tap(find.text('Ver en todas las categorías'));
        await tester.pump();

        expect(find.text('Café Pasado'), findsOneWidget);
        expect(find.text('Seco de Pollo'), findsNothing);
      },
    );

    testWidgets(
      'chip Favoritos muestra estado vacío o solo favoritos de la sucursal y corazón muestra SnackBar con Deshacer',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(400, 800);

        await tester.pumpWidget(
          _menuApp(menuViewModel: menuVm, favoritesViewModel: favoritesVm),
        );

        // Sin favoritos: estado vacío específico.
        await tester.tap(find.byKey(const Key('menu_chip_favorites')));
        await tester.pump();
        expect(find.byKey(const Key('menu_favorites_empty')), findsOneWidget);
        expect(
          find.text('Toca el corazón de un producto para guardarlo aquí'),
          findsOneWidget,
        );

        // Volver a Todos y marcar Seco de Pollo como favorito (cuadrícula).
        await tester.tap(find.byKey(const Key('menu_chip_all')));
        await tester.pump();

        await tester.tap(find.byKey(const Key('product_favorite_1')));
        await tester.pumpAndSettle();
        expect(find.text('Guardado en favoritos'), findsOneWidget);
        expect(find.text('Deshacer'), findsOneWidget);

        // El chip Favoritos ahora muestra solo Seco de Pollo.
        await tester.tap(find.byKey(const Key('menu_chip_favorites')));
        await tester.pumpAndSettle();
        expect(find.text('Seco de Pollo'), findsOneWidget);
        expect(find.text('Café Pasado'), findsNothing);

        // En pantalla angosta (lista ProductCard) también aparece el corazón.
        tester.view.physicalSize = const Size(320, 640);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('product_favorite_1')), findsOneWidget);

        await tester.tap(find.byKey(const Key('product_favorite_1')));
        await tester.pumpAndSettle();
        expect(find.text('Quitado de favoritos'), findsOneWidget);
        expect(find.byKey(const Key('menu_favorites_empty')), findsOneWidget);

        // Deshacer vuelve a guardarlo.
        await tester.tap(find.text('Deshacer'));
        await tester.pumpAndSettle();
        expect(find.text('Seco de Pollo'), findsOneWidget);
      },
    );
  });
}
