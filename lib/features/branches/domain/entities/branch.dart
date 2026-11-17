import 'package:equatable/equatable.dart';

/// Sucursal de un restaurante que el cliente puede elegir (DERCAS 12, RF-37).
class Branch extends Equatable {
  const Branch({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.restauranteId,
    required this.restauranteNombre,
    required this.abierta,
    this.telefono,
  });

  final int id;
  final String nombre;
  final String direccion;
  final int restauranteId;
  final String restauranteNombre;

  /// Atiende ahora según su horario (lo calcula el servidor).
  final bool abierta;
  final String? telefono;

  @override
  List<Object?> get props => [
    id,
    nombre,
    direccion,
    restauranteId,
    restauranteNombre,
    abierta,
    telefono,
  ];
}
