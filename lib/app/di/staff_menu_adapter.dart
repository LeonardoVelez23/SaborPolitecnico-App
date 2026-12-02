import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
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
