import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/tipo_cliente.dart';

/// Datos del formulario de registro de cliente (RF-01).
class Registration extends Equatable {
  const Registration({
    required this.identificacion,
    required this.nombres,
    required this.apellidos,
    required this.correo,
    required this.tipoCliente,
    required this.contrasenia,
    required this.aceptaTerminos,
    required this.versionLegal,
    this.telefono,
  });

  final String identificacion;
  final String nombres;
  final String apellidos;
  final String correo;
  final String? telefono;
  final TipoCliente? tipoCliente;
  final String contrasenia;

  /// Aceptó los términos y la política de datos (LOPDP).
  final bool aceptaTerminos;

  /// Versión de los textos legales que leyó y aceptó (de `GET /legal`).
  final String? versionLegal;

  @override
  List<Object?> get props => [
    identificacion,
    nombres,
    apellidos,
    correo,
    telefono,
    tipoCliente,
    contrasenia,
    aceptaTerminos,
    versionLegal,
  ];
}
