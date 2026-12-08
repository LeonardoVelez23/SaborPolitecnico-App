import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';

/// Reglas de los pedidos para el personal, puras. Reflejan las del backend
/// (RN-01 a RN-04, RN-10, RN-14, RN-40): la app solo ofrece lo que la API va
/// a aceptar.
abstract final class StaffRules {
  static const _kitchen = {
    StaffOrderStatus.solicitado,
    StaffOrderStatus.confirmado,
    StaffOrderStatus.enPreparacion,
  };

  /// Cola de cocina (RF-58): por preparar, ordenada por la hora en que debe
  /// estar listo (`COALESCE(hora_retiro, creación)`): primero el retiro más
  /// próximo; los pedidos sin hora cuentan desde que se hicieron.
  static List<StaffOrder> kitchenQueue(Iterable<StaffOrder> orders) =>
      orders.where((o) => _kitchen.contains(o.estado)).toList()..sort((a, b) {
        final byDue = a.dueAt.compareTo(b.dueAt);
        if (byDue != 0) return byDue;
        final byDate = a.createdAt.compareTo(b.createdAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });

  /// Pedidos de [orders] que llegan a la cola de [role] y merecen un aviso
  /// sonoro (RF-101): cocina, los que entran a su cola; caja, los
  /// solicitados. Los demás roles no reciben avisos.
  static List<StaffOrder> alertQueue(
    Iterable<StaffOrder> orders,
    StaffRole role,
  ) {
    if (!role.hearsNewOrders) return const [];
    if (role == StaffRole.cocinero) return kitchenQueue(orders);
    return orders
        .where((o) => o.estado == StaffOrderStatus.solicitado)
        .toList();
  }

  /// Listos para servir (RF-57), del más antiguo al más nuevo.
  static List<StaffOrder> readyQueue(Iterable<StaffOrder> orders) =>
      _oldestFirst(orders.where((o) => o.estado == StaffOrderStatus.listo));

  /// Tablero de caja (RF-59): en curso y entregados sin cobrar.
  static List<StaffOrder> cashierBoard(Iterable<StaffOrder> orders) =>
      _oldestFirst(orders.where(isOpen));

  /// Pedidos abiertos de una mesa (RN-39). Si no se conocen los pagos
  /// ([paymentsKnown] falso), los entregados se dan por cerrados.
  static List<StaffOrder> tableOrders(
    Iterable<StaffOrder> orders,
    int tableId, {
    required bool paymentsKnown,
  }) => _oldestFirst(
    orders.where(
      (o) =>
          o.mesa?.id == tableId &&
          (paymentsKnown ? isOpen(o) : !o.estado.isFinal),
    ),
  );

  /// No cancelado, y sin entregar o entregado sin pago aprobado.
  static bool isOpen(StaffOrder order) =>
      order.estado != StaffOrderStatus.cancelado &&
      (order.estado != StaffOrderStatus.entregado || !order.isPaid);

  /// Siguientes estados que [role] puede dar a [order] (sin cancelar).
  static List<StaffOrderStatus> nextStatuses(StaffOrder order, StaffRole role) {
    final estado = order.estado;
    if (role == StaffRole.mesero) {
      return estado == StaffOrderStatus.listo
          ? const [StaffOrderStatus.entregado]
          : const [];
    }
    return switch (estado) {
      StaffOrderStatus.solicitado =>
        role == StaffRole.cocinero
            ? const [StaffOrderStatus.enPreparacion]
            : const [StaffOrderStatus.confirmado],
      StaffOrderStatus.confirmado => const [StaffOrderStatus.enPreparacion],
      StaffOrderStatus.enPreparacion => const [StaffOrderStatus.listo],
      StaffOrderStatus.listo =>
        role.isCashier ? const [StaffOrderStatus.entregado] : const [],
      _ => const [],
    };
  }

  /// Cambios al pasar [order] a [to]. Desde confirmado necesita responsable
  /// (RN-02): si no tiene, queda quien lo avanza; el cocinero que inicia la
  /// preparación queda como preparador. El mesero solo envía el estado
  /// (RN-40).
  static StaffOrderUpdate changesFor(
    StaffOrder order,
    StaffOrderStatus to,
    StaffActor actor, {
    String? pickupCode,
    bool withoutCode = false,
  }) {
    final needsCode = requiresPickupCode(order, to);
    final code = needsCode && !withoutCode ? pickupCode : null;
    final skip = needsCode && withoutCode;
    if (actor.role == StaffRole.mesero) {
      return StaffOrderUpdate(
        estado: to,
        codigoRetiro: code,
        entregaSinCodigo: skip,
      );
    }
    final needsOwner =
        to != StaffOrderStatus.cancelado && order.empleadoId == null;
    final cookStarts =
        to == StaffOrderStatus.enPreparacion &&
        order.preparacionId == null &&
        actor.role == StaffRole.cocinero;
    return StaffOrderUpdate(
      estado: to,
      empleadoId: needsOwner ? actor.id : null,
      preparacionId: cookStarts ? actor.id : null,
      codigoRetiro: code,
      entregaSinCodigo: skip,
    );
  }

  /// Entregar un pedido en línea exige el código de retiro del cliente
  /// (RF-98); los presenciales y los que el servidor marca sin código
  /// (`requiere_codigo` falso) se entregan directo.
  static bool requiresPickupCode(StaffOrder order, StaffOrderStatus to) =>
      to == StaffOrderStatus.entregado && order.needsPickupCode;

  /// Código de retiro bien formado: exactamente 4 dígitos.
  static bool isPickupCode(String? code) =>
      code != null && RegExp(r'^\d{4}$').hasMatch(code);

  /// Solo caja cancela, y solo pedidos no finalizados (RN-03).
  static bool canCancel(StaffOrder order, StaffRole role) =>
      role.isCashier && !order.estado.isFinal;

  /// Se cobra en caja desde confirmado, nunca cancelado, si no hay pago
  /// aprobado o reembolsado (RN-10).
  static bool canCharge(StaffOrder order, StaffRole role) {
    if (!role.isCashier) return false;
    if (order.estado == StaffOrderStatus.solicitado ||
        order.estado == StaffOrderStatus.cancelado) {
      return false;
    }
    final estado = order.payment?.estado;
    return estado == null ||
        estado == StaffPaymentStatus.pendiente ||
        estado == StaffPaymentStatus.rechazado;
  }

  /// Con tarjeta o transferencia se exige el número de referencia (RN-14).
  static bool referenceRequired(StaffPaymentMethod method) =>
      method != StaffPaymentMethod.efectivo;

  /// Minutos desde que se hizo el pedido.
  static int elapsedMinutes(StaffOrder order, DateTime now) {
    final minutes = now.difference(order.createdAt).inMinutes;
    return minutes < 0 ? 0 : minutes;
  }

  static List<StaffOrder> _oldestFirst(Iterable<StaffOrder> orders) =>
      orders.toList()..sort((a, b) {
        final byDate = a.createdAt.compareTo(b.createdAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });
}
