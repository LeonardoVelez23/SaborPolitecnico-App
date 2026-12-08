import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';

/// Producto del carrito armado desde un pedido anterior («Pedir de nuevo»),
/// ya con los datos vigentes del menú.
class ReorderItem extends Equatable {
  const ReorderItem({required this.product, required this.cantidad, this.nota});

  final CartProduct product;
  final int cantidad;
  final String? nota;

  @override
  List<Object?> get props => [product, cantidad, nota];
}

/// Resumen de lo que pasó al repetir un pedido, para decírselo al cliente.
class ReorderNotice extends Equatable {
  const ReorderNotice({
    required this.added,
    this.unavailable = const [],
    this.priceChanged = const [],
    this.adjusted = const [],
  });

  /// Productos agregados al carrito.
  final int added;

  /// Productos que ya no están o están agotados.
  final List<String> unavailable;

  /// Productos cuyo precio cambió desde el pedido.
  final List<String> priceChanged;

  /// Productos cuya cantidad se bajó al stock disponible.
  final List<String> adjusted;

  @override
  List<Object?> get props => [added, unavailable, priceChanged, adjusted];
}
