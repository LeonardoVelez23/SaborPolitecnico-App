import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.precio,
    required this.stock,
    required this.disponible,
    required this.categoriaId,
    this.sucursalId,
    this.descripcion,
    this.categoriaNombre,
    this.imagenCodigo,
    this.imageUrl,
  });

  final int id;
  final String codigo;
  final String nombre;
  final String? descripcion;
  final double precio;

  /// Unidades disponibles (`cantidad_disponible`).
  final int stock;

  /// `estado == 'disponible'` en el backend.
  final bool disponible;
  final int categoriaId;

  /// Sucursal del producto (el carrito no mezcla sucursales, RF-39).
  final int? sucursalId;
  final String? categoriaNombre;

  /// Nombre del asset de la foto (ver `AppAssets.producto`).
  final String? imagenCodigo;

  /// URL pública de la foto del producto en el servidor (`imagen_url`).
  final String? imageUrl;

  /// Se puede pedir ahora: disponible y con stock.
  bool get canOrder => disponible && stock > 0;

  @override
  List<Object?> get props => [
    id,
    codigo,
    nombre,
    descripcion,
    precio,
    stock,
    disponible,
    categoriaId,
    sucursalId,
    categoriaNombre,
    imagenCodigo,
    imageUrl,
  ];
}
