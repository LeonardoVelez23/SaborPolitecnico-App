import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/session/expiry_scheduler.dart';
import 'package:sabor_politecnico/core/session/inactivity_watcher.dart';
import 'package:sabor_politecnico/core/session/jwt_expiry.dart';
import 'package:sabor_politecnico/core/session/session_controller.dart';
import 'package:sabor_politecnico/core/session/session_status.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

export 'package:sabor_politecnico/core/session/session_status.dart';

/// Estado global de la sesión. El router redirige según este estado.
///
/// Delega el vencimiento del JWT a [ExpiryScheduler] y el tiempo sin
/// interacción a [InactivityWatcher].
class SessionCubit extends Cubit<SessionStatus> implements SessionController {
  SessionCubit(
    this._tokenStorage, {
    required this._expiryScheduler,
    required this._inactivityWatcher,
  }) : super(SessionStatus.unknown);

  final TokenStorage _tokenStorage;
  final ExpiryScheduler _expiryScheduler;
  final InactivityWatcher _inactivityWatcher;

  SessionUser? _user;

  /// Usuario de la sesión abierta; `null` sin sesión o si el login no lo
  /// indicó (se trata como cliente).
  @override
  SessionUser? get user => _user;

  bool get _isStaff => _user?.isStaff ?? false;

  /// Al abrir la app (arranque en frío) se recupera la sesión del cliente
  /// solo si el token sigue vigente y la app pasó a segundo plano hace menos
  /// del límite de inactividad: así no se pierde la sesión cuando Android
  /// cierra la app en segundo plano para liberar memoria. En otro caso (o si es
  /// personal, que necesita su sucursal) hay que volver a iniciarla.
  Future<void> restore() async {
    try {
      final token = await _tokenStorage.read();
      final lastActive = await _tokenStorage.readLastActive();
      final user = token == null ? null : _clientFrom(token);
      if (token != null && user != null && lastActive != null) {
        _expiryScheduler.trackToken(token);
        if (_expiryScheduler.hasExpiry &&
            !_expiryScheduler.isExpired &&
            !_inactivityWatcher.isIdleSince(lastActive, isStaff: false)) {
          _user = user;
          emit(SessionStatus.authenticated);
          _startTimers();
          return;
        }
      }
    } on Exception {
      // Almacenamiento ilegible: se pide iniciar sesión.
    }
    _expiryScheduler.clear();
    await _safeClear();
    emit(SessionStatus.unauthenticated);
  }

  /// Cliente del token, o null si es personal o el token no lo indica.
  static SessionUser? _clientFrom(String token) {
    final claims = jwtClaims(token);
    if (claims case {'id': final int id, 'rol': 'cliente'}) {
      final nombres = claims['nombres'];
      return SessionUser(
        id: id,
        rol: 'cliente',
        nombre: nombres is String ? nombres : '',
      );
    }
    return null;
  }

  /// Inicia la sesión con el JWT recibido en el login y, si se conoce, el
  /// usuario (el router lleva al personal a sus pantallas).
  @override
  Future<void> start(String token, {SessionUser? user}) async {
    await _tokenStorage.save(token);
    _user = user;
    _expiryScheduler.trackToken(token);
    emit(SessionStatus.authenticated);
    _startTimers();
  }

  /// Cierra la sesión: logout manual o respuesta 401 (RF-04).
  @override
  Future<void> end() => _close(SessionStatus.unauthenticated);

  /// La sesión venció: hay que volver a iniciarla.
  Future<void> expire() => _close(SessionStatus.expired);

  /// El usuario tocó la pantalla: reinicia la cuenta de inactividad.
  void userActivity() {
    if (state != SessionStatus.authenticated) return;
    _inactivityWatcher.reset(isStaff: _isStaff, onTimeout: expire);
  }

  /// La app pasó a segundo plano: guarda el último uso (por si la cierran).
  Future<void> appPaused() async {
    if (state != SessionStatus.authenticated) return;
    _inactivityWatcher.cancel();
    try {
      await _tokenStorage.saveLastActive(_inactivityWatcher.now());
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
    if (_expiryScheduler.isExpired ||
        _inactivityWatcher.isIdleSince(lastActive, isStaff: _isStaff)) {
      await expire();
    } else {
      _startTimers();
    }
  }

  void _startTimers() {
    _expiryScheduler.schedule(expire);
    userActivity();
  }

  Future<void> _close(SessionStatus status) async {
    _expiryScheduler.clear();
    _inactivityWatcher.cancel();
    _user = null;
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
    _expiryScheduler.cancel();
    _inactivityWatcher.cancel();
    return super.close();
  }
}
