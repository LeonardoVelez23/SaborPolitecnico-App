import 'package:sabor_politecnico/features/auth/domain/entities/user.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';

/// Usuario tal como lo devuelve `POST /auth/login` (campo `user`).
///
/// Solo se leen los campos necesarios: el backend también envía
/// `reset_password_token` y fechas internas que la app no debe guardar.
class UserModel {
  const UserModel({
    required this.id,
    required this.identificacion,
    required this.nombres,
    required this.apellidos,
    required this.correoElectronico,
    required this.rol,
    this.telefono,
    this.sucursalId,
    this.cargo,
    this.restauranteId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: _parseInt(json['id']),
    identificacion: _string(json['identificacion']),
    nombres: _string(json['nombres']),
    apellidos: _string(json['apellidos']),
    correoElectronico: _string(json['correo_electronico']),
    rol: _string(json['rol']),
    telefono: json['telefono'] as String?,
    sucursalId: switch (json['sucursal_id']) {
      final int id => id,
      _ => null,
    },
    cargo: switch (json['cargo']) {
      final String c when c.trim().isNotEmpty => c.trim().toLowerCase(),
      _ => null,
    },
    restauranteId: switch (json['restaurante_id']) {
      final int id => id,
      _ => null,
    },
  );

  final int id;
  final String identificacion;
  final String nombres;
  final String apellidos;
  final String correoElectronico;
  final String rol;
  final String? telefono;
  final int? sucursalId;
  final String? cargo;
  final int? restauranteId;

  User toEntity() => User(
    id: id,
    identificacion: identificacion,
    nombres: nombres,
    apellidos: apellidos,
    correo: correoElectronico,
    rol: UserRole.fromApi(rol),
    telefono: telefono,
    sucursalId: sucursalId,
    cargo: cargo,
    restauranteId: restauranteId,
  );

  static int _parseInt(Object? value) => switch (value) {
    final int v => v,
    final String v => int.tryParse(v) ?? 0,
    _ => 0,
  };

  static String _string(Object? value) => value?.toString() ?? '';
}
