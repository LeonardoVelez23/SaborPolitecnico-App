import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/image_url.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';

/// Respuesta de `GET/PUT carrito`:
/// `{items: [{producto_id, cantidad, nota?, producto: {...}}]}`.
abstract final class CartModel {
  static Cart fromJson(Object? json) {
    if (json case {'items': final List<Object?> items}) {
      // setQuantity aplica el tope (stock vigente y 50) y descarta los
      // productos que ya no se pueden pedir.
      return items
          .map(_item)
          .fold<Cart>(
            const Cart(),
            (cart, item) =>
                cart.setQuantity(item.$1, item.$2).setNote(item.$1.id, item.$3),
          );
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }

  static (CartProduct, int, String?) _item(Object? json) {
    if (json case {
      'cantidad': final int cantidad,
      'producto':
          {
            'id': final int id,
            'nombre': final String nombre,
            'precio': final num precio,
            'cantidad_disponible': final int stock,
            'estado': final String estado,
          } &&
          final Map<String, Object?> producto,
    }) {
      final imagen = producto['imagen_codigo'];
      return (
        CartProduct(
          id: id,
          nombre: nombre,
          precio: precio.toDouble(),
          // Un producto no disponible no se puede pedir: tope 0.
          stock: estado == 'disponible' ? stock : 0,
          imagenCodigo: imagen is String ? imagen : null,
          imageUrl: parseImageUrl(producto['imagen_url']),
          sucursalId: switch (producto['sucursal_id']) {
            final int id => id,
            _ => null,
          },
        ),
        cantidad,
        switch (json) {
          {'nota': final String nota} => Cart.cleanNote(nota),
          _ => null,
        },
      );
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }

  /// Cuerpo de `PUT carrito`.
  static Map<String, Object> toJson(Cart cart) => {
    'items': [
      for (final item in cart.items)
        {
          'producto_id': item.product.id,
          'cantidad': item.cantidad,
          'nota': ?item.nota,
        },
    ],
  };
}
