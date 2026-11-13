import 'package:equatable/equatable.dart';

/// Lo que el carrito necesita de un producto del menú (copia al agregarlo).
class CartProduct extends Equatable {
  const CartProduct({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
    this.imagenCodigo,
  });

  final int id;
  final String nombre;
  final double precio;

  /// Unidades disponibles cuando se agregó al carrito.
  final int stock;
  final String? imagenCodigo;

  @override
  List<Object?> get props => [id, nombre, precio, stock, imagenCodigo];
}
