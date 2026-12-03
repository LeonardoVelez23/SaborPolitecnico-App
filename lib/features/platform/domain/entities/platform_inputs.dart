import 'package:equatable/equatable.dart';

/// Datos de un restaurante para crearlo o editarlo (`POST`/`PUT /restaurantes`).
/// Los opcionales vacíos son `null`.
class RestaurantInput extends Equatable {
  const RestaurantInput({
    required this.nombre,
    this.ruc,
    this.telefono,
    this.correo,
  });

  final String nombre;
  final String? ruc;
  final String? telefono;
  final String? correo;

  @override
  List<Object?> get props => [nombre, ruc, telefono, correo];
}

/// Datos de una sucursal nueva (`POST /sucursales`, con `restaurante_id`).
/// Latitud y longitud van juntas o ninguna.
class BranchInput extends Equatable {
  const BranchInput({
    required this.restauranteId,
    required this.nombre,
    required this.direccion,
    this.telefono,
    this.latitud,
    this.longitud,
  });

  final int restauranteId;
  final String nombre;
  final String direccion;
  final String? telefono;
  final double? latitud;
  final double? longitud;

  @override
  List<Object?> get props => [
    restauranteId,
    nombre,
    direccion,
    telefono,
    latitud,
    longitud,
  ];
}

/// Administrador de un restaurante nuevo (`POST /empleados` con cargo
/// `admin_restaurante`). El cargo no se elige y nunca puede ser `superadmin`.
class RestaurantAdminInput extends Equatable {
  const RestaurantAdminInput({
    required this.restauranteId,
    required this.identificacion,
    required this.nombres,
    required this.apellidos,
    required this.correo,
    required this.contrasenia,
    this.telefono,
  });

  /// Cargo único que esta app asigna a un empleado nuevo.
  static const cargo = 'admin_restaurante';

  final int restauranteId;
  final String identificacion;
  final String nombres;
  final String apellidos;
  final String correo;
  final String contrasenia;
  final String? telefono;

  @override
  List<Object?> get props => [
    restauranteId,
    identificacion,
    nombres,
    apellidos,
    correo,
    contrasenia,
    telefono,
  ];
}

/// Administrador de restaurante tal como lo devuelve `GET /empleados`.
class RestaurantAdmin extends Equatable {
  const RestaurantAdmin({
    required this.id,
    required this.restauranteId,
    required this.nombres,
    required this.apellidos,
    required this.correo,
    this.telefono,
  });

  final int id;
  final int restauranteId;
  final String nombres;
  final String apellidos;
  final String correo;
  final String? telefono;

  String get fullName => '$nombres $apellidos'.trim();

  @override
  List<Object?> get props => [
    id,
    restauranteId,
    nombres,
    apellidos,
    correo,
    telefono,
  ];
}
