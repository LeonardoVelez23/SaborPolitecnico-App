import 'package:sabor_politecnico/core/errors/message_code.dart';

/// Lo que el carrito necesita saber de la sucursal para la hora de retiro,
/// sin importar el feature `branches` (lo arma `lib/app/`).
class PickupInfo {
  const PickupInfo({
    this.estimatedMinutes,
    this.isOpenNow = true,
    this.isOpenAt,
    this.pausedUntil,
    this.hasDelivery = false,
  });

  /// Minutos aproximados para tener el pedido listo; `null` si no se informa.
  final int? estimatedMinutes;

  /// La sucursal atiende ahora (si no, «lo antes posible» no es posible).
  final bool isOpenNow;

  /// Si atiende en un instante dado; `null` = sin restricción de horario.
  final bool Function(DateTime moment)? isOpenAt;

  /// Hasta cuándo el local no recibe pedidos (RF-100); `null` si no está en
  /// pausa.
  final DateTime? pausedUntil;

  /// La sucursal tiene envíos a domicilio activos (`envio != null`).
  final bool hasDelivery;

  /// En pausa en el instante [now].
  bool isPausedAt(DateTime now) =>
      pausedUntil != null && now.isBefore(pausedUntil!);

  /// «Lo antes posible» es posible: atiende ahora y no está en pausa.
  bool canAsapAt(DateTime now) => isOpenNow && !isPausedAt(now);

  /// Hora sugerida para programar cuando el local está en pausa: la primera
  /// posterior al fin de la pausa (múltiplo de 5 minutos) que además cumple
  /// la anticipación mínima. `null` si no hay pausa.
  DateTime? suggestedPickup(DateTime now) {
    final until = pausedUntil;
    if (until == null || !isPausedAt(now)) return null;
    var after = DateTime(
      until.year,
      until.month,
      until.day,
      until.hour,
      until.minute + (5 - until.minute % 5) % 5,
    );
    if (!after.isAfter(until)) after = after.add(const Duration(minutes: 5));
    final earliest = PickupRules.earliest(now);
    return after.isBefore(earliest) ? earliest : after;
  }
}

/// Reglas puras de la hora de retiro (el servidor aplica las mismas).
abstract final class PickupRules {
  /// Anticipación mínima y máxima de un retiro programado.
  static const minLead = Duration(minutes: 15);
  static const maxLead = Duration(hours: 24);

  /// Revisa la elección: `null` en [pickup] es «lo antes posible».
  static MessageCode? validate(
    DateTime? pickup, {
    required DateTime now,
    PickupInfo info = const PickupInfo(),
  }) {
    if (pickup == null) {
      if (!info.isOpenNow) return MessageCode.pickupClosedNow;
      return info.isPausedAt(now) ? MessageCode.pickupBranchPaused : null;
    }
    if (pickup.isBefore(now.add(minLead))) return MessageCode.pickupTooSoon;
    if (pickup.isAfter(now.add(maxLead))) return MessageCode.pickupTooFar;
    // Un retiro programado después de la pausa sí se acepta (RF-100).
    if (info.isPausedAt(now) && !pickup.isAfter(info.pausedUntil!)) {
      return MessageCode.pickupBeforePauseEnds;
    }
    if (info.isOpenAt case final isOpenAt? when !isOpenAt(pickup)) {
      return MessageCode.pickupOutsideHours;
    }
    return null;
  }

  /// Primera hora ofrecida: [minLead] después de [now], redondeada hacia
  /// arriba a múltiplos de 5 minutos.
  static DateTime earliest(DateTime now) {
    final base = now.add(minLead);
    final extra = (5 - base.minute % 5) % 5;
    return DateTime(
      base.year,
      base.month,
      base.day,
      base.hour,
      base.minute + extra,
    );
  }

  /// Hoy o mañana (según [tomorrow]) a la hora [hour]:[minute] de [now].
  static DateTime at(
    DateTime now, {
    required bool tomorrow,
    required int hour,
    required int minute,
  }) =>
      DateTime(now.year, now.month, now.day + (tomorrow ? 1 : 0), hour, minute);
}
