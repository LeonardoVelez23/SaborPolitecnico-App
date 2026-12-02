import 'dart:async';

import 'package:sabor_politecnico/core/session/jwt_expiry.dart';

/// Programa el vencimiento del JWT según su marca `exp`.
class ExpiryScheduler {
  ExpiryScheduler({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  DateTime? _expiresAt;
  Timer? _timer;

  /// Extrae y guarda la fecha de vencimiento del [token] (`null` si no tiene).
  void trackToken(String token) {
    _expiresAt = jwtExpiry(token);
  }

  /// Si el token actual trae fecha de vencimiento.
  bool get hasExpiry => _expiresAt != null;

  /// Si ya alcanzó o superó la fecha de vencimiento.
  bool get isExpired {
    final expiresAt = _expiresAt;
    return expiresAt != null && !_now().isBefore(expiresAt);
  }

  /// Programa (o reprograma) el temporizador de vencimiento.
  void schedule(void Function() onExpired) {
    _timer?.cancel();
    if (_expiresAt case final expiresAt?) {
      _timer = Timer(expiresAt.difference(_now()), onExpired);
    }
  }

  /// Cancela el temporizador y limpia la fecha de vencimiento.
  void clear() {
    _timer?.cancel();
    _timer = null;
    _expiresAt = null;
  }

  /// Cancela el temporizador activo sin alterar la fecha registrada.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
