import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/menu.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';

import '../../helpers/menu_fixtures.dart';

class _MockGetMenu extends Mock implements GetMenuUseCase {}

void main() {
  group('MenuViewModel — búsqueda local y chip de favoritos', () {
    late _MockGetMenu getMenu;
    late MenuViewModel viewModel;

    final seco = product(
      id: 1,
      nombre: 'Seco de Pollo',
      descripcion: 'Arroz amarillo con maduro y ensalada',
      categoriaId: almuerzos.id,
    );
    final encebollado = product(
      id: 2,
      nombre: 'Encebollado Manabita',
      descripcion: 'Pescado albacora con limón y chifle',
      categoriaId: almuerzos.id,
    );
    final cafe = product(
      id: 3,
      nombre: 'Café Pasado',
      descripcion: 'Grano tostado de Manabí',
      categoriaId: bebidas.id,
    );

    final menuBranch1 = Menu(
      categories: const [almuerzos, bebidas],
      products: [seco, encebollado, cafe],
    );

    setUp(() {
      getMenu = _MockGetMenu();
      when(() => getMenu(1)).thenAnswer((_) async => Success(menuBranch1));
      when(() => getMenu(2)).thenAnswer(
        (_) async => Success(
          Menu(
            categories: const [bebidas],
            products: [product(id: 99, nombre: 'Jugo', categoriaId: 2)],
          ),
        ),
      );
      viewModel = MenuViewModel(getMenu);
    });

    tearDown(() => viewModel.close());

    test(
      'filtra localmente por nombre y descripción sin tildes ni mayúsculas sin llamar a la API',
      () async {
        await viewModel.showBranch(1);
        verify(() => getMenu(1)).called(1);

        // Búsqueda sin tilde encuentra «Café Pasado».
        viewModel.setQuery('CAFE');
        expect(viewModel.state.query, 'CAFE');
        expect(viewModel.state.visibleProducts, [cafe]);

        // Búsqueda en descripción con tilde/sin tilde encuentra «Encebollado».
        viewModel.setQuery('limon');
        expect(viewModel.state.visibleProducts, [encebollado]);

        // Limpiar búsqueda devuelve todo.
        viewModel.clearQuery();
        expect(viewModel.state.query, '');
        expect(viewModel.state.visibleProducts, [seco, encebollado, cafe]);

        // Ninguna llamada extra al repositorio al buscar o limpiar.
        verifyNever(() => getMenu(any()));
      },
    );

    test(
      'combina búsqueda con categoría y detecta coincidencias en otras categorías',
      () async {
        await viewModel.showBranch(1);

        viewModel.selectCategory(almuerzos.id);
        viewModel.setQuery('manabi');

        // «Encebollado Manabita» está en Almuerzos; «Café Pasado» (Manabí) está
        // en Bebidas.
        expect(viewModel.state.visibleProducts, [encebollado]);
        expect(viewModel.state.queryMatchedProducts, [encebollado, cafe]);

        // Al buscar «café» dentro de Almuerzos: 0 en categoría, 1 en el resto.
        viewModel.setQuery('cafe');
        expect(viewModel.state.visibleProducts, isEmpty);
        expect(viewModel.state.queryMatchedProducts, [cafe]);

        // «Ver en todas las categorías» limpia la categoría y mantiene el texto.
        viewModel.selectCategory(null);
        expect(viewModel.state.query, 'cafe');
        expect(viewModel.state.visibleProducts, [cafe]);
      },
    );

    test(
      'chip Favoritos filtra solo los favoritos de la sucursal actual y se combina con búsqueda',
      () async {
        await viewModel.showBranch(1);
        // Incluye un ID de otra sucursal (999) que no está en el menú actual.
        const favoriteIds = {1, 3, 999};

        viewModel.selectFavorites();
        expect(viewModel.state.onlyFavorites, isTrue);
        expect(viewModel.state.selectedCategoryId, isNull);
        expect(viewModel.state.visibleProductsFor(favoriteIds), [seco, cafe]);

        // Combinado con búsqueda local.
        viewModel.setQuery('pollo');
        expect(viewModel.state.visibleProductsFor(favoriteIds), [seco]);

        // Elegir una categoría desactiva Favoritos.
        viewModel.selectCategory(bebidas.id);
        expect(viewModel.state.onlyFavorites, isFalse);
        expect(viewModel.state.selectedCategoryId, bebidas.id);
      },
    );

    test('cambiar de sucursal reinicia query y chip de favoritos', () async {
      await viewModel.showBranch(1);
      viewModel
        ..selectFavorites()
        ..setQuery('cafe');

      await viewModel.showBranch(2);

      expect(viewModel.state.query, '');
      expect(viewModel.state.onlyFavorites, isFalse);
      expect(viewModel.state.selectedCategoryId, isNull);
    });

    test('MenuState incluye query y onlyFavorites en Equatable props', () {
      const base = MenuState(status: MenuStatus.ready);
      expect(base, isNot(equals(base.copyWith(query: 'pollo'))));
      expect(base, isNot(equals(base.copyWith(onlyFavorites: true))));
    });
  });
}
