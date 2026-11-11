import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

enum SessionStatus { unknown, authenticated, unauthenticated }

/// Estado global de la sesión. El router redirige según este estado.
class SessionCubit extends Cubit<SessionStatus> {
  SessionCubit(this._tokenStorage) : super(SessionStatus.unknown);

  final TokenStorage _tokenStorage;

  /// Revisa si hay un token guardado (al abrir la app).
  Future<void> restore() async {
    try {
      final token = await _tokenStorage.read();
      final hasToken = token != null && token.isNotEmpty;
      emit(
        hasToken ? SessionStatus.authenticated : SessionStatus.unauthenticated,
      );
    } on Exception {
      // Almacenamiento corrupto (p. ej. tras restaurar un backup en Android).
      await _safeClear();
      emit(SessionStatus.unauthenticated);
    }
  }

  /// Inicia la sesión con el JWT recibido en el login.
  Future<void> start(String token) async {
    await _tokenStorage.save(token);
    emit(SessionStatus.authenticated);
  }

  /// Cierra la sesión: logout manual o respuesta 401 (RF-04).
  Future<void> end() async {
    await _safeClear();
    emit(SessionStatus.unauthenticated);
  }

  Future<void> _safeClear() async {
    try {
      await _tokenStorage.clear();
    } on Exception {
      // Si no se puede borrar, igual se cierra la sesión en memoria.
    }
  }
}
