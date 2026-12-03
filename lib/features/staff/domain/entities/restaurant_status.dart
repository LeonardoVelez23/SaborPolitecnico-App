import 'package:equatable/equatable.dart';

/// Estado del restaurante del empleado (`GET /restaurantes/mio/estado`).
class RestaurantStatus extends Equatable {
  const RestaurantStatus({
    required this.id,
    required this.nombre,
    required this.suspendido,
    this.motivo,
    this.suspendidoEn,
  });

  final int id;
  final String nombre;
  final bool suspendido;

  /// Mensaje que dejó la plataforma al suspenderlo.
  final String? motivo;
  final DateTime? suspendidoEn;

  @override
  List<Object?> get props => [id, nombre, suspendido, motivo, suspendidoEn];
}
