import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/favorites/favorites_repository_impl.dart';

void main() {
  group('FavoritesRepositoryImpl', () {
    late MemoryKeyValueStore store;
    late FavoritesRepositoryImpl repository;

    setUp(() {
      store = MemoryKeyValueStore();
      repository = FavoritesRepositoryImpl(store);
    });

    test('sin datos guardados devuelve conjuntos vacíos', () async {
      expect(await repository.getFavoriteProducts(), isEmpty);
      expect(await repository.getFavoriteBranches(), isEmpty);
    });

    test(
      'guarda y lee favoritos de productos en JSON bajo favoritos_productos',
      () async {
        await repository.saveFavoriteProducts({9, 2, 5});

        expect(
          await store.read(FavoritesRepositoryImpl.productsKey),
          '[2,5,9]',
        );
        expect(await repository.getFavoriteProducts(), {2, 5, 9});
        expect(await repository.getFavoriteBranches(), isEmpty);
      },
    );

    test(
      'guarda y lee favoritos de sucursales en JSON bajo favoritos_sucursales',
      () async {
        await repository.saveFavoriteBranches({12, 3});

        expect(
          await store.read(FavoritesRepositoryImpl.branchesKey),
          '[3,12]',
        );
        expect(await repository.getFavoriteBranches(), {3, 12});
        expect(await repository.getFavoriteProducts(), isEmpty);
      },
    );

    test('guardar un conjunto vacío persiste lista JSON vacía', () async {
      await repository.saveFavoriteProducts({1, 2});
      await repository.saveFavoriteProducts(const {});

      expect(await store.read(FavoritesRepositoryImpl.productsKey), '[]');
      expect(await repository.getFavoriteProducts(), isEmpty);
    });

    test('tolera JSON inválido o tipos inesperados sin fallar', () async {
      await store.write(FavoritesRepositoryImpl.productsKey, '{no es json');
      await store.write(
        FavoritesRepositoryImpl.branchesKey,
        '{"not":"a_list"}',
      );

      expect(await repository.getFavoriteProducts(), isEmpty);
      expect(await repository.getFavoriteBranches(), isEmpty);

      await store.write(
        FavoritesRepositoryImpl.productsKey,
        '[1, "dos", null, 4, true]',
      );
      expect(await repository.getFavoriteProducts(), {1, 4});
    });
  });
}
