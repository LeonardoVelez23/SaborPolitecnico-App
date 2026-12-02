import 'package:sabor_politecnico/features/auth/domain/entities/registration.dart';

Registration registration({
  String identificacion = '1312345678',
  String correo = 'ana@espam.edu.ec',
  String? telefono = '0987654321',
  String contrasenia = 'Segura#2026',
  bool aceptaTerminos = true,
  String? versionLegal = '2026-11-13',
}) => Registration(
  identificacion: identificacion,
  nombres: 'Ana',
  apellidos: 'Mera',
  correo: correo,
  telefono: telefono,
  contrasenia: contrasenia,
  aceptaTerminos: aceptaTerminos,
  versionLegal: versionLegal,
);
