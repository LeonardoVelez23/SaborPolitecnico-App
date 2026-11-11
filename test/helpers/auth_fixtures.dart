import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/user_role.dart';

const cliente = User(
  id: 7,
  identificacion: '1312345678',
  nombres: 'Ana',
  apellidos: 'Mera',
  correo: 'ana.mera@espam.edu.ec',
  rol: UserRole.cliente,
  telefono: '0987654321',
  tipoCliente: 'Estudiante',
);

const clienteSession = AuthSession(token: 'jwt-cliente', user: cliente);

AuthSession sessionWithRole(UserRole rol) => AuthSession(
  token: 'jwt-${rol.name}',
  user: User(
    id: 1,
    identificacion: '0900000000',
    nombres: 'Luis',
    apellidos: 'Pérez',
    correo: 'luis@espam.edu.ec',
    rol: rol,
  ),
);

/// Cuerpo real de `POST /auth/login` (incluye campos que la app ignora).
Map<String, dynamic> loginResponseJson() => {
  'success': true,
  'message': 'Inicio de sesión exitoso',
  'token': 'jwt-cliente',
  'user': {
    'id': 7,
    'identificacion': '1312345678',
    'nombres': 'Ana',
    'apellidos': 'Mera',
    'correo_electronico': 'ana.mera@espam.edu.ec',
    'telefono': '0987654321',
    'tipo_cliente': 'Estudiante',
    'reset_password_token': '123456',
    'reset_password_expires': null,
    'createdAt': '2026-08-01T10:00:00.000Z',
    'updatedAt': '2026-08-01T10:00:00.000Z',
    'rol': 'cliente',
  },
};
