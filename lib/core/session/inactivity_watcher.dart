import 'dart:async';

/// Controla el tiempo sin interacción del usuario (10 min para clientes,
/// 15 min para el personal, RN-41).
class InactivityWatcher {
  InactivityWatcher({
    this.inactivityTimeout = const Duration(minutes: 10),
    this.staffInactivityTimeout = const Duration(minutes: 15),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration inactivityTimeout;
  final Duration staffInactivityTimeout;
  final DateTime Function() _now;
  Timer? _timer;

  /// Hora actual del reloj inyectado.
  DateTime now() => _now();

  Duration _timeout({required bool isStaff}) =>
      isStaff ? staffInactivityTimeout : inactivityTimeout;

  /// Si transcurrió el límite de inactividad desde [lastActive].
  bool isIdleSince(DateTime? lastActive, {required bool isStaff}) =>
      lastActive != null &&
      _now().difference(lastActive) >= _timeout(isStaff: isStaff);

  /// Reinicia la cuenta regresiva de inactividad.
  void reset({required bool isStaff, required void Function() onTimeout}) {
    _timer?.cancel();
    _timer = Timer(_timeout(isStaff: isStaff), onTimeout);
  }

  /// Detiene el temporizador activo.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
