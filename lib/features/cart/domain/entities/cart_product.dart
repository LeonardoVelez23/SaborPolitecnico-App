import 'package:equatable/equatable.dart';

/// Lo que el carrito necesita de un producto del menú (copia al agregarlo).
class CartProduct extends Equatable {
  const CartProduct({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
    this.imagenCodigo,
    this.imageUrl,
    this.sucursalId,
  });

  final int id;
  final String nombre;
  final double precio;

  /// Unidades disponibles cuando se agregó al carrito.
  final int stock;
  final String? imagenCodigo;

  /// URL pública de la foto del producto en el servidor (`imagen_url`).
  final String? imageUrl;

  /// Sucursal del producto: un carrito es de una sola sucursal (RF-39).
  final int? sucursalId;

  @override
  List<Object?> get props => [
    id,
    nombre,
    precio,
    stock,
    imagenCodigo,
    imageUrl,
    sucursalId,
  ];
}
