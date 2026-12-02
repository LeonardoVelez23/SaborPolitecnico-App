import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/menu.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/domain/repositories/menu_repository.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';

import '../../helpers/menu_fixtures.dart';

class _MockRepository extends Mock implements MenuRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  void stub({
    Result<List<Category>> categories = const Success([almuerzos, bebidas]),
    Result<List<Product>>? products,
  }) {
    when(() => repository.getCategories(1)).thenAnswer((_) async => categories);
    when(
      () => repository.getProducts(1),
    ).thenAnswer((_) async => products ?? const Success(<Product>[]));
  }

  test('oculta "no disponible", deja agotados al final y ordena', () async {
    stub(
      products: Success([
        product(id: 1, nombre: 'Seco de pollo', stock: 0),
        product(id: 2, nombre: 'arroz con menestra'),
        product(id: 3, nombre: 'Retirado', disponible: false),
        product(id: 4, nombre: 'Bandeja', stock: 5),
      ]),
    );

    final result = await GetMenuUseCase(repository)(1);

    final menu = (result as Success<Menu>).value;
    expect(menu.products.map((p) => p.id), [2, 4, 1]);
  });

  test('solo las categorías con productos visibles', () async {
    stub(
      products: Success([
        product(id: 1, nombre: 'Bandeja'),
        product(id: 2, nombre: 'Jugo', categoriaId: 2, disponible: false),
      ]),
    );

    final menu = ((await GetMenuUseCase(repository)(1)) as Success<Menu>).value;

    expect(menu.categories, [almuerzos]);
  });

  test('si falla una de las dos peticiones devuelve el error', () async {
    stub(categories: const Failed(NetworkFailure('Sin conexión')));

    final result = await GetMenuUseCase(repository)(1);

    expect((result as Failed).failure, const NetworkFailure('Sin conexión'));
  });
}
