import 'package:equatable/equatable.dart';

/// Producto del menú de la sucursal para tomar un pedido de mesa (RF-56).
class TakeOrderProduct extends Equatable {
  const TakeOrderProduct({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
    required this.categoria,
    this.imagenCodigo,
    this.imageUrl,
  });

  final int id;
  final String nombre;
  final double precio;

  /// Unidades disponibles; con 0 no se puede pedir.
  final int stock;
  final String categoria;
  final String? imagenCodigo;
  final String? imageUrl;

  /// Tope por producto: el stock y 50 unidades (RN-06).
  int get maxUnits => stock < 50 ? stock : 50;

  @override
  List<Object?> get props => [
    id,
    nombre,
    precio,
    stock,
    categoria,
    imagenCodigo,
    imageUrl,
  ];
}
