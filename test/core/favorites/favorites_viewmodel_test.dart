import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/favorites/favorites_repository_impl.dart';
import 'package:sabor_politecnico/core/favorites/favorites_state.dart';
import 'package:sabor_politecnico/core/favorites/favorites_viewmodel.dart';

void main() {
  group('FavoritesViewModel', () {
    late MemoryKeyValueStore store;
    late FavoritesRepositoryImpl repository;
    late FavoritesViewModel viewModel;

    setUp(() {
      store = MemoryKeyValueStore({
        FavoritesRepositoryImpl.productsKey: '[1,3]',
        FavoritesRepositoryImpl.branchesKey: '[10]',
      });
      repository = FavoritesRepositoryImpl(store);
      viewModel = FavoritesViewModel(repository);
    });

    tearDown(() => viewModel.close());

    test('load recupera productos y sucursales guardados', () async {
      expect(viewModel.state.loaded, isFalse);

      await viewModel.load();

      expect(viewModel.state.loaded, isTrue);
      expect(viewModel.state.productIds, {1, 3});
      expect(viewModel.state.branchIds, {10});
      expect(viewModel.state.isProductFavorite(1), isTrue);
      expect(viewModel.state.isProductFavorite(2), isFalse);
      expect(viewModel.state.isBranchFavorite(10), isTrue);
      expect(viewModel.state.isBranchFavorite(11), isFalse);
    });

    test('toggleProduct agrega, quita y persiste en el almacén', () async {
      await viewModel.load();

      final added = await viewModel.toggleProduct(7);
      expect(added, isTrue);
      expect(viewModel.state.productIds, {1, 3, 7});
      expect(await repository.getFavoriteProducts(), {1, 3, 7});

      final afterRemove = await viewModel.toggleProduct(1);
      expect(afterRemove, isFalse);
      expect(viewModel.state.productIds, {3, 7});
      expect(await repository.getFavoriteProducts(), {3, 7});
    });

    test(
      'setProductFavorite restaura un estado explícito (Deshacer)',
      () async {
        await viewModel.load();

        await viewModel.setProductFavorite(3, favorite: false);
        expect(viewModel.state.isProductFavorite(3), isFalse);

        await viewModel.setProductFavorite(3, favorite: true);
        expect(viewModel.state.isProductFavorite(3), isTrue);
        expect(await repository.getFavoriteProducts(), {1, 3});
      },
    );

    test('toggleBranch y setBranchFavorite persisten sucursales', () async {
      await viewModel.load();

      expect(await viewModel.toggleBranch(20), isTrue);
      expect(viewModel.state.branchIds, {10, 20});
      expect(await repository.getFavoriteBranches(), {10, 20});

      expect(await viewModel.toggleBranch(10), isFalse);
      expect(viewModel.state.branchIds, {20});

      await viewModel.setBranchFavorite(10, favorite: true);
      expect(viewModel.state.branchIds, {10, 20});
      expect(await repository.getFavoriteBranches(), {10, 20});
    });

    test(
      'los favoritos sobreviven al recrear el ViewModel (nuevo inicio de sesión)',
      () async {
        await viewModel.load();
        await viewModel.toggleProduct(99);
        await viewModel.toggleBranch(42);
        await viewModel.close();

        final nextSessionVm = FavoritesViewModel(repository);
        addTearDown(nextSessionVm.close);
        await nextSessionVm.load();

        expect(nextSessionVm.state.productIds, {1, 3, 99});
        expect(nextSessionVm.state.branchIds, {10, 42});
      },
    );

    test('FavoritesState compara todos sus campos con Equatable', () {
      const a = FavoritesState(productIds: {1}, branchIds: {2}, loaded: true);
      const b = FavoritesState(productIds: {1}, branchIds: {2}, loaded: true);
      const c = FavoritesState(productIds: {1}, branchIds: {2}, loaded: false);
      const d = FavoritesState(
        productIds: {1, 3},
        branchIds: {2},
        loaded: true,
      );

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
      expect(a, isNot(equals(d)));
    });
  });
}
