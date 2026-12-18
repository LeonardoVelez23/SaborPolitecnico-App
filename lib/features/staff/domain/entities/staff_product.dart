import 'package:equatable/equatable.dart';

/// Producto de la sucursal tal como lo ve el personal para marcarlo como
/// disponible o agotado (RF-99).
class StaffProduct extends Equatable {
  const StaffProduct({
    required this.id,
    required this.nombre,
    required this.disponible,
    this.categoria = '',
    this.precio = 0,
  });

  final int id;
  final String nombre;

  /// `estado == 'disponible'`: los clientes lo ven en el menú.
  final bool disponible;
  final String categoria;
  final double precio;

  StaffProduct copyWith({bool? disponible}) => StaffProduct(
    id: id,
    nombre: nombre,
    disponible: disponible ?? this.disponible,
    categoria: categoria,
    precio: precio,
  );

  @override
  List<Object?> get props => [id, nombre, disponible, categoria, precio];
}
