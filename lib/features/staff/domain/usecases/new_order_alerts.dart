import 'package:sabor_politecnico/core/alerts/new_order_alert.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/new_order_detector.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/new_order_sound_preferences.dart';

/// Avisa con sonido cuando la recarga de pedidos trae uno nuevo en la cola
/// del rol (RF-101), si el personal no apagó el sonido.
class NewOrderAlerts {
  NewOrderAlerts(this._alert, this._preferences);

  final NewOrderAlert _alert;
  final NewOrderSoundPreferences _preferences;
  final NewOrderDetector _detector = NewOrderDetector();

  /// Pide el permiso del sistema (una sola vez) si el rol oye avisos y no
  /// apagó el sonido.
  Future<void> prepare(StaffRole role) async {
    if (role.hearsNewOrders && await _preferences.isEnabled()) {
      await _alert.ensurePermission();
    }
  }

  /// Revisa una carga de pedidos; avisa solo de los nuevos. La primera carga
  /// nunca avisa. Devuelve cuántos pedidos nuevos hubo en la cola del rol.
  Future<int> onOrdersLoaded(
    Iterable<StaffOrder> orders,
    StaffRole role,
  ) async {
    final fresh = _detector.detect(orders, role);
    if (fresh.isNotEmpty && await _preferences.isEnabled()) {
      await _alert.notify(fresh.length);
    }
    return fresh.length;
  }
}
