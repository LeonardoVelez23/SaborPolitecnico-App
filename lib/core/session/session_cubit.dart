import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/session/jwt_expiry.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

/// `expired`: sin sesión porque venció (20 minutos desde el login o
/// [SessionCubit.inactivityTimeout] sin usar la app). El login lo avisa.
enum SessionStatus { unknown, authenticated, unauthenticated, expired }

/// Estado global de la sesión. El router redirige según este estado.
///
/// La sesión termina sola:
/// - al vencer el token (el backend lo emite por 20 minutos, fijos desde el
///   login, sin renovación);
/// - tras [inactivityTimeout] sin tocar la pantalla, también si la app
///   estuvo en segundo plano o cerrada.
class SessionCubit extends Cubit<SessionStatus> {
  SessionCubit(
    this._tokenStorage, {
    this.inactivityTimeout = const Duration(minutes: 5),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(SessionStatus.unknown);

  final TokenStorage _tokenStorage;
  final Duration inactivityTimeout;
  final DateTime Function() _now;

  DateTime? _expiresAt;
  Timer? _expiryTimer;
  Timer? _idleTimer;

  /// Revisa si hay un token guardado (al abrir la app).
  Future<void> restore() async {
    try {
      final token = await _tokenStorage.read();
      if (token == null || token.isEmpty) {
        emit(SessionStatus.unauthenticated);
        return;
      }
      final lastActive = await _tokenStorage.readLastActive();
      _expiresAt = jwtExpiry(token);
      if (_isExpired() || _idleSince(lastActive)) {
        await expire();
        return;
      }
      emit(SessionStatus.authenticated);
      _startTimers();
    } on Exception {
      // Almacenamiento corrupto (p. ej. tras restaurar un backup en Android).
      await _safeClear();
      emit(SessionStatus.unauthenticated);
    }
  }

  /// Inicia la sesión con el JWT recibido en el login.
  Future<void> start(String token) async {
    await _tokenStorage.save(token);
    _expiresAt = jwtExpiry(token);
    emit(SessionStatus.authenticated);
    _startTimers();
  }

  /// Cierra la sesión: logout manual o respuesta 401 (RF-04).
  Future<void> end() => _close(SessionStatus.unauthenticated);

  /// La sesión venció: hay que volver a iniciarla.
  Future<void> expire() => _close(SessionStatus.expired);

  /// El usuario tocó la pantalla: reinicia la cuenta de inactividad.
  void userActivity() {
    if (state != SessionStatus.authenticated) return;
    _idleTimer?.cancel();
    _idleTimer = Timer(inactivityTimeout, expire);
  }

  /// La app pasó a segundo plano: guarda el último uso (por si la cierran).
  Future<void> appPaused() async {
    if (state != SessionStatus.authenticated) return;
    _idleTimer?.cancel();
    try {
      await _tokenStorage.saveLastActive(_now());
    } on Exception {
      // Sin el registro, al volver se usa el reloj en memoria del token.
    }
  }

  /// La app volvió a primer plano: los temporizadores pudieron atrasarse
  /// con el teléfono en reposo, así que se revisa con el reloj.
  Future<void> appResumed() async {
    if (state != SessionStatus.authenticated) return;
    DateTime? lastActive;
    try {
      lastActive = await _tokenStorage.readLastActive();
    } on Exception {
      lastActive = null;
    }
    if (_isExpired() || _idleSince(lastActive)) {
      await expire();
    } else {
      _startTimers();
    }
  }

  bool _isExpired() {
    final expiresAt = _expiresAt;
    return expiresAt != null && !_now().isBefore(expiresAt);
  }

  bool _idleSince(DateTime? lastActive) =>
      lastActive != null && _now().difference(lastActive) >= inactivityTimeout;

  void _startTimers() {
    _expiryTimer?.cancel();
    if (_expiresAt case final expiresAt?) {
      _expiryTimer = Timer(expiresAt.difference(_now()), expire);
    }
    userActivity();
  }

  Future<void> _close(SessionStatus status) async {
    _expiryTimer?.cancel();
    _idleTimer?.cancel();
    _expiresAt = null;
    await _safeClear();
    if (!isClosed) emit(status);
  }

  Future<void> _safeClear() async {
    try {
      await _tokenStorage.clear();
    } on Exception {
      // Si no se puede borrar, igual se cierra la sesión en memoria.
    }
  }

  @override
  Future<void> close() {
    _expiryTimer?.cancel();
    _idleTimer?.cancel();
    return super.close();
  }
}
