import 'package:sabor_politecnico/app/coordinators/menu_cart_mapper.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/reorder.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

/// Productos de un pedido anterior listos para el carrito, la sucursal y el
/// resumen para el cliente.
class ReorderPlan {
  const ReorderPlan({
    required this.branchId,
    required this.items,
    required this.notice,
  });

  final int branchId;
  final List<ReorderItem> items;
  final ReorderNotice notice;
}

/// «Pedir de nuevo»: cruza `orders` (el pedido), `menu` (lo vigente de su
/// sucursal) y `cart` (lo que se puede agregar). Omite los productos que ya
/// no están o están agotados, baja las cantidades al stock, avisa de los
/// cambios de precio y conserva las notas.
class ReorderUseCase {
  const ReorderUseCase(this._menu);

  final GetMenuUseCase _menu;

  Future<Result<ReorderPlan>> call(Order order) async {
    final branchId = order.place?.sucursalId;
    if (branchId == null) return Failed(AppFailure(MessageCode.unexpected));
    final menu = await _menu(branchId);
    if (menu case Failed(:final failure)) return Failed(failure);
    final products = {
      for (final p in (menu as Success).value.products) p.id: p,
    };

    final items = <ReorderItem>[];
    final unavailable = <String>[];
    final priceChanged = <String>[];
    final adjusted = <String>[];
    for (final line in order.lines) {
      final product = products[line.productoId];
      if (product == null || !product.canOrder) {
        unavailable.add(line.nombre);
        continue;
      }
      final cartProduct = toCartProduct(product);
      final quantity = line.cantidad.clamp(1, Cart.topeDe(cartProduct));
      if (quantity < line.cantidad) adjusted.add(product.nombre);
      if ((product.precio - line.precioUnitario).abs() >= 0.005) {
        priceChanged.add(product.nombre);
      }
      items.add(
        ReorderItem(product: cartProduct, cantidad: quantity, nota: line.nota),
      );
    }
    if (items.isEmpty) {
      return Failed(ValidationFailure(MessageCode.reorderNothing));
    }
    return Success(
      ReorderPlan(
        branchId: branchId,
        items: items,
        notice: ReorderNotice(
          added: items.length,
          unavailable: unavailable,
          priceChanged: priceChanged,
          adjusted: adjusted,
        ),
      ),
    );
  }
}
