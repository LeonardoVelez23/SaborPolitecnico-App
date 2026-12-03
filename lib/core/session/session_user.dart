import 'package:equatable/equatable.dart';

/// Quién tiene la sesión abierta, con lo mínimo que la app necesita para
/// decidir a dónde ir (RF-54): el rol y, para el personal, su sucursal.
///
/// Vive solo en memoria: al cerrar la app la sesión se cierra (RN-41).
class SessionUser extends Equatable {
  const SessionUser({
    required this.id,
    required this.rol,
    required this.nombre,
    this.sucursalId,
    this.cargo,
    this.restauranteId,
  });

  final int id;

  /// Valor `rol` del backend: `cliente`, `admin`, `cajero`, `empleado`,
  /// `cocinero` o `mesero`.
  final String rol;
  final String nombre;

  /// Sucursal del empleado; `null` en clientes y en el personal sin sucursal.
  final int? sucursalId;

  /// Cargo del personal (`superadmin`, `admin_restaurante`, `admin`,
  /// `cajero`...); `null` en clientes. Decide el alcance (RN-21), que el
  /// `rol` no distingue.
  final String? cargo;

  /// Restaurante del empleado; `null` en clientes y en el superadmin.
  final int? restauranteId;

  bool get isStaff => rol != 'cliente';

  @override
  List<Object?> get props => [
    id,
    rol,
    nombre,
    sucursalId,
    cargo,
    restauranteId,
  ];
}
