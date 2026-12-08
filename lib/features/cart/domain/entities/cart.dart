import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';

class CartItem extends Equatable {
  const CartItem({required this.product, required this.cantidad, this.nota});

  final CartProduct product;
  final int cantidad;

  /// Indicación para la cocina («sin cebolla»); `null` si no hay.
  final String? nota;

  bool get hasNote => nota != null;

  double get subtotal => product.precio * cantidad;

  /// Tope de unidades: el stock que había y el máximo del backend (RN-06).
  int get maxCantidad => Cart.topeDe(product);

  bool get canIncrease => cantidad < maxCantidad;

  @override
  List<Object?> get props => [product, cantidad, nota];
}

/// Carrito de compras (RF-13). Inmutable: cada cambio devuelve uno nuevo.
/// El total es una referencia con el precio del menú; el que vale lo
/// calcula el servidor al crear el pedido (RN-07).
class Cart extends Equatable {
  const Cart([this.items = const []]);

  /// Igual que el backend: máximo 50 unidades de un producto por pedido.
  static const maxPorProducto = 50;

  /// Largo máximo de la nota de un producto (igual que el backend).
  static const maxNota = 140;

  /// Nota sin espacios sobrantes y recortada al máximo; `null` si queda vacía.
  static String? cleanNote(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    return text.length > maxNota
        ? text.substring(0, maxNota).trimRight()
        : text;
  }

  static int topeDe(CartProduct product) =>
      max(0, min(product.stock, maxPorProducto));

  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;

  /// Sucursal de sus productos (todos son de la misma); `null` si está vacío.
  int? get sucursalId => items.firstOrNull?.product.sucursalId;

  /// Agregar [product] obliga a vaciarlo: es de otra sucursal.
  bool isFromOtherBranch(CartProduct product) =>
      !isEmpty &&
      product.sucursalId != null &&
      sucursalId != null &&
      product.sucursalId != sucursalId;

  /// Unidades en total (contador de la pestaña).
  int get unidades => items.fold(0, (sum, i) => sum + i.cantidad);

  double get total => items.fold(0, (sum, i) => sum + i.subtotal);

  int quantityOf(int productId) =>
      items.where((i) => i.product.id == productId).firstOrNull?.cantidad ?? 0;

  /// Suma una unidad (o agrega el producto) sin pasar del tope. Si es de
  /// otra sucursal, el carrito empieza de nuevo con él (RF-39).
  Cart add(CartProduct product) => isFromOtherBranch(product)
      ? const Cart().setQuantity(product, 1)
      : setQuantity(product, quantityOf(product.id) + 1);

  /// Fija la cantidad de un producto: 0 lo quita; nunca pasa del tope.
  Cart setQuantity(CartProduct product, int cantidad) {
    final nueva = cantidad.clamp(0, topeDe(product));
    final index = items.indexWhere((i) => i.product.id == product.id);
    final next = [...items];
    if (nueva == 0) {
      if (index >= 0) next.removeAt(index);
    } else if (index >= 0) {
      next[index] = CartItem(
        product: product,
        cantidad: nueva,
        nota: next[index].nota,
      );
    } else {
      next.add(CartItem(product: product, cantidad: nueva));
    }
    return Cart(next);
  }

  /// Nota de un producto del carrito ([nota] vacía la quita). Si el producto
  /// no está, no cambia nada.
  Cart setNote(int productId, String? nota) {
    final index = items.indexWhere((i) => i.product.id == productId);
    if (index < 0) return this;
    final next = [...items];
    next[index] = CartItem(
      product: next[index].product,
      cantidad: next[index].cantidad,
      nota: cleanNote(nota),
    );
    return Cart(next);
  }

  /// Nota de un producto, o `null`.
  String? noteOf(int productId) =>
      items.where((i) => i.product.id == productId).firstOrNull?.nota;

  /// Este carrito más los productos de [other] que no tiene (los de este
  /// mandan). Se usa para no perder lo guardado en el servidor.
  Cart mergedWith(Cart other) => other.sucursalId != sucursalId && !isEmpty
      // Lo guardado es de otra sucursal: no se mezcla, manda lo local.
      ? this
      : Cart([
          ...items,
          ...other.items.where((i) => quantityOf(i.product.id) == 0),
        ]);

  Cart remove(int productId) =>
      Cart(items.where((i) => i.product.id != productId).toList());

  @override
  List<Object?> get props => [items];
}
