import 'package:equatable/equatable.dart';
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
    this.tipoCliente,
  });

  final int id;
  final String identificacion;
  final String nombres;
  final String apellidos;
  final String correo;
  final UserRole rol;
  final String? telefono;

  /// Estudiante, Docente, Personal Administrativo o Persona externa.
  /// Solo existe para clientes.
  final String? tipoCliente;

  String get nombreCompleto => '$nombres $apellidos'.trim();

  @override
  List<Object?> get props => [
    id,
    identificacion,
    nombres,
    apellidos,
    correo,
    rol,
    telefono,
    tipoCliente,
  ];
}
