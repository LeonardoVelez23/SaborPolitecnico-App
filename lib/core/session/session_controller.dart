import 'package:sabor_politecnico/core/session/session_user.dart';

/// Contrato mínimo para iniciar o cerrar la sesión y consultar al usuario
/// activo sin acoplarse a `SessionCubit`.
abstract interface class SessionController {
  /// Usuario de la sesión abierta; `null` sin sesión o si el login no lo
  /// indicó (se trata como cliente).
  SessionUser? get user;

  /// Inicia la sesión con el JWT recibido en el login y, si se conoce, el
  /// usuario (el router lleva al personal a sus pantallas).
  Future<void> start(String token, {SessionUser? user});

  /// Cierra la sesión: logout manual o respuesta 401 (RF-04).
  Future<void> end();
}
