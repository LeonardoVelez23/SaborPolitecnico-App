import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';

/// Detecta los pedidos que llegaron a la cola del rol desde la última carga
/// (RF-101). Pura: guarda solo los ids ya vistos.
///
/// La primera carga solo registra los pedidos que ya había: no avisa.
class NewOrderDetector {
  final Set<int> _seen = {};
  bool _primed = false;

  /// Pedidos de la cola de [role] que no se habían visto en cargas
  /// anteriores. Cocina: los que entran a su cola (por preparar); caja: los
  /// solicitados. Los demás roles nunca reciben aviso.
  List<StaffOrder> detect(Iterable<StaffOrder> orders, StaffRole role) {
    final all = orders.toList();
    final fresh = [
      for (final order in all)
        if (!_seen.contains(order.id)) order,
    ];
    _seen.addAll(all.map((o) => o.id));
    if (!_primed) {
      _primed = true;
      return const [];
    }
    final queue = StaffRules.alertQueue(fresh, role).map((o) => o.id).toSet();
    return [
      for (final order in fresh)
        if (queue.contains(order.id)) order,
    ];
  }
}
