import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.identificacion,
    required this.nombres,
    required this.apellidos,
    required this.correo,
    required this.rol,
    this.telefono,
    this.sucursalId,
    this.cargo,
    this.restauranteId,
  });

  final int id;
  final String identificacion;
  final String nombres;
  final String apellidos;
  final String correo;
  final UserRole rol;
  final String? telefono;

  /// Sucursal del empleado (`sucursal_id`); `null` en clientes.
  final int? sucursalId;

  /// Cargo del personal (`cargo`); `null` en clientes.
  final String? cargo;

  /// Restaurante del empleado (`restaurante_id`); `null` en clientes.
  final int? restauranteId;

  String get nombreCompleto => '$nombres $apellidos'.trim();

  /// Lo que la sesión guarda del usuario (rol y sucursal, RF-54).
  SessionUser toSessionUser() => SessionUser(
    id: id,
    rol: rol.name,
    nombre: nombreCompleto,
    sucursalId: sucursalId,
    cargo: cargo,
    restauranteId: restauranteId,
  );

  @override
  List<Object?> get props => [
    id,
    identificacion,
    nombres,
    apellidos,
    correo,
    rol,
    telefono,
    sucursalId,
    cargo,
    restauranteId,
  ];
}
