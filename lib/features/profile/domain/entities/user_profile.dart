import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/domain/tipo_cliente.dart';

/// Datos del cliente de la sesión (RF-06).
class UserProfile extends Equatable {
  const UserProfile({
    required this.identificacion,
    required this.nombres,
    required this.apellidos,
    required this.correo,
    this.telefono,
    this.tipoCliente,
    this.fotoActualizadaEn,
  });

  final String identificacion;
  final String nombres;
  final String apellidos;
  final String correo;
  final String? telefono;
  final TipoCliente? tipoCliente;

  /// Null si no tiene foto de perfil.
  final DateTime? fotoActualizadaEn;

  bool get hasPhoto => fotoActualizadaEn != null;

  /// Mismo perfil con otra fecha de foto (null: sin foto).
  UserProfile withPhotoDate(DateTime? date) => UserProfile(
    identificacion: identificacion,
    nombres: nombres,
    apellidos: apellidos,
    correo: correo,
    telefono: telefono,
    tipoCliente: tipoCliente,
    fotoActualizadaEn: date,
  );

  String get nombreCompleto => '$nombres $apellidos'.trim();

  /// Iniciales para el avatar sin foto ("AM").
  String get iniciales => [nombres, apellidos]
      .where((p) => p.trim().isNotEmpty)
      .map((p) => p.trim()[0])
      .join()
      .toUpperCase();

  @override
  List<Object?> get props => [
    identificacion,
    nombres,
    apellidos,
    correo,
    telefono,
    tipoCliente,
    fotoActualizadaEn,
  ];
}

/// Cambios que el cliente puede hacer a sus datos desde la app.
/// La identificación y el correo no se cambian aquí (identifican la cuenta).
class ProfileChanges extends Equatable {
  const ProfileChanges({
    required this.nombres,
    required this.apellidos,
    required this.telefono,
    required this.tipoCliente,
  });

  final String nombres;
  final String apellidos;
  final String telefono;
  final TipoCliente? tipoCliente;

  @override
  List<Object?> get props => [nombres, apellidos, telefono, tipoCliente];
}

/// Foto ya lista para enviar (la app la reduce a 512 px).
typedef PhotoBytes = Uint8List;
