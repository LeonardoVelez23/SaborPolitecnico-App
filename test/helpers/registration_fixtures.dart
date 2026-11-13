import 'package:sabor_politecnico/features/auth/domain/entities/registration.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/tipo_cliente.dart';

Registration registration({
  String identificacion = '1312345678',
  String correo = 'ana@espam.edu.ec',
  String? telefono = '0987654321',
  TipoCliente? tipoCliente = TipoCliente.estudiante,
  String contrasenia = 'Segura#2026',
  bool aceptaTerminos = true,
  String? versionLegal = '2026-11-13',
}) => Registration(
  identificacion: identificacion,
  nombres: 'Ana',
  apellidos: 'Mera',
  correo: correo,
  telefono: telefono,
  tipoCliente: tipoCliente,
  contrasenia: contrasenia,
  aceptaTerminos: aceptaTerminos,
  versionLegal: versionLegal,
);
