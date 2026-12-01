import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/session/jwt_expiry.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

/// `expired`: sin sesión porque venció (20 minutos desde el login o
/// [SessionCubit.inactivityTimeout] sin usar la app). El login lo avisa.
enum SessionStatus { unknown, authenticated, unauthenticated, expired }

/// Estado global de la sesión. El router redirige según este estado.
///
/// La sesión termina sola:
/// - al vencer el token (el backend lo emite por 20 minutos, fijos desde el
///   login, sin renovación);
/// - tras [inactivityTimeout] sin tocar la pantalla (el personal,
///   [staffInactivityTimeout], RN-41), también si la app estuvo en segundo
///   plano;
/// - al cerrar la app: al abrirla de nuevo hay que iniciar sesión.
class SessionCubit extends Cubit<SessionStatus> {
  SessionCubit(
    this._tokenStorage, {
    this.inactivityTimeout = const Duration(minutes: 10),
    this.staffInactivityTimeout = const Duration(minutes: 15),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(SessionStatus.unknown);

  final TokenStorage _tokenStorage;
  final Duration inactivityTimeout;
  final Duration staffInactivityTimeout;
  final DateTime Function() _now;

  SessionUser? _user;

  /// Usuario de la sesión abierta; `null` sin sesión o si el login no lo
  /// indicó (se trata como cliente).
  SessionUser? get user => _user;

  Duration get _idleTimeout =>
      _user?.isStaff ?? false ? staffInactivityTimeout : inactivityTimeout;

  DateTime? _expiresAt;
  Timer? _expiryTimer;
  Timer? _idleTimer;

  /// Al abrir la app (arranque en frío) se recupera la sesión del cliente
  /// solo si el token sigue vigente y la app pasó a segundo plano hace menos
  /// de [inactivityTimeout]: así no se pierde la sesión cuando Android cierra
  /// la app en segundo plano para liberar memoria. En otro caso (o si es
  /// personal, que necesita su sucursal) hay que volver a iniciarla.
  Future<void> restore() async {
    try {
      final token = await _tokenStorage.read();
      final lastActive = await _tokenStorage.readLastActive();
      final user = token == null ? null : _clientFrom(token);
      if (token != null && user != null && lastActive != null) {
        _expiresAt = jwtExpiry(token);
        if (_expiresAt != null && !_isExpired() && !_idleSince(lastActive)) {
          _user = user;
          emit(SessionStatus.authenticated);
          _startTimers();
          return;
        }
      }
    } on Exception {
      // Almacenamiento ilegible: se pide iniciar sesión.
    }
    _expiresAt = null;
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
  Future<void> start(String token, {SessionUser? user}) async {
    await _tokenStorage.save(token);
    _user = user;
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
    _idleTimer = Timer(_idleTimeout, expire);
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
      lastActive != null && _now().difference(lastActive) >= _idleTimeout;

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
    _expiryTimer?.cancel();
    _idleTimer?.cancel();
    return super.close();
  }
}
