import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Datos del cliente de la sesión (RF-06).
class UserProfile extends Equatable {
  const UserProfile({
    required this.identificacion,
    required this.nombres,
    required this.apellidos,
    required this.correo,
    this.telefono,
    this.fotoActualizadaEn,
    this.hasPassword = true,
  });

  final String identificacion;
  final String nombres;
  final String apellidos;
  final String correo;
  final String? telefono;

  /// Null si no tiene foto de perfil.
  final DateTime? fotoActualizadaEn;

  bool get hasPhoto => fotoActualizadaEn != null;

  /// `clave_propia`: false si la cuenta se creó con Google y aún no fijó
  /// una contraseña (RN-33). Entonces "Cambiar contraseña" es "Crear
  /// contraseña" y eliminar la cuenta se confirma con Google.
  final bool hasPassword;

  /// Mismo perfil con otra fecha de foto (null: sin foto).
  UserProfile withPhotoDate(DateTime? date) => UserProfile(
    identificacion: identificacion,
    nombres: nombres,
    apellidos: apellidos,
    correo: correo,
    telefono: telefono,
    fotoActualizadaEn: date,
    hasPassword: hasPassword,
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
    fotoActualizadaEn,
    hasPassword,
  ];
}

/// Cambios que el cliente puede hacer a sus datos desde la app.
/// La identificación y el correo no se cambian aquí (identifican la cuenta).
class ProfileChanges extends Equatable {
  const ProfileChanges({
    required this.nombres,
    required this.apellidos,
    required this.telefono,
  });

  final String nombres;
  final String apellidos;
  final String telefono;

  @override
  List<Object?> get props => [nombres, apellidos, telefono];
}

/// Foto ya lista para enviar (la app la reduce a 512 px).
typedef PhotoBytes = Uint8List;
