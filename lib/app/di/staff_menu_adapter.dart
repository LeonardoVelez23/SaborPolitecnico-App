import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/repositories/menu_repository.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_catalog_source.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/take_order_product.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_menu_source.dart';

/// Une el menú del cliente con la toma de pedido del personal: un feature
/// no importa a otro, así que la app los conecta aquí.
class MenuForStaff implements StaffMenuSource {
  const MenuForStaff(this._getMenu);

  final GetMenuUseCase _getMenu;

  @override
  Future<Result<List<TakeOrderProduct>>> load(int sucursalId) async {
    switch (await _getMenu(sucursalId)) {
      case Success(:final value):
        final categories = {for (final c in value.categories) c.id: c.nombre};
        return Success([
          for (final p in value.products)
            TakeOrderProduct(
              id: p.id,
              nombre: p.nombre,
              precio: p.precio,
              stock: p.canOrder ? p.stock : 0,
              categoria: p.categoriaNombre ?? categories[p.categoriaId] ?? '',
              imagenCodigo: p.imagenCodigo,
              imageUrl: p.imageUrl,
            ),
        ]);
      case Failed(:final failure):
        return Failed(failure);
    }
  }
}

/// Une el catálogo del cliente con la gestión de productos del personal
/// (RF-99): lista todos los productos de la sucursal, también los que ya
/// están marcados como «no disponible» (el menú del cliente los oculta).
class CatalogForStaff implements StaffCatalogSource {
  const CatalogForStaff(this._repository);

  final MenuRepository _repository;

  @override
  Future<Result<List<StaffProduct>>> load(int sucursalId) async {
    final (categoriesResult, productsResult) = await (
      _repository.getCategories(sucursalId),
      _repository.getProducts(sucursalId),
    ).wait;
    switch (productsResult) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(value: final products):
        // Las categorías solo dan el nombre; sin ellas se lista sin categoría.
        final categories = switch (categoriesResult) {
          Success(:final value) => {for (final c in value) c.id: c.nombre},
          Failed() => const <int, String>{},
        };
        return Success([
          for (final p in products)
            StaffProduct(
              id: p.id,
              nombre: p.nombre,
              disponible: p.disponible,
              precio: p.precio,
              categoria: p.categoriaNombre ?? categories[p.categoriaId] ?? '',
            ),
        ]);
    }
  }
}
