import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_schedule.dart';

/// Tipo de estado horario útil para mostrar al cliente (sin textos fijos de
/// idioma; la capa de presentación lo traduce con `l10n`).
enum BranchScheduleKind {
  /// Abierto sin hora de cierre conocida (p. ej. `horario == null`).
  open,

  /// Abierto con hora de cierre (p. ej. "Abierto · cierra a las 22:00").
  openUntil,

  /// Cerrado sin próxima apertura conocida.
  closed,

  /// Cerrado y abre más tarde hoy ("Cerrado · abre hoy a las 18:00").
  opensToday,

  /// Cerrado y abre mañana ("Cerrado · abre mañana a las 08:00").
  opensTomorrow,

  /// Cerrado y abre otro día de la semana ("Cerrado · abre el lunes a las 08:00").
  opensOnWeekday,
}

/// Estado horario evaluado para un instante concreto.
class BranchScheduleStatus extends Equatable {
  const BranchScheduleStatus({
    required this.isOpen,
    required this.kind,
    this.time,
    this.weekday,
  });

  final bool isOpen;
  final BranchScheduleKind kind;

  /// Hora en formato `HH:MM` para cierre o próxima apertura.
  final String? time;

  /// Día de la semana ([DateTime.monday]..[DateTime.sunday]) cuando
  /// [kind] es [BranchScheduleKind.opensOnWeekday].
  final int? weekday;

  @override
  List<Object?> get props => [isOpen, kind, time, weekday];
}

/// Evalúa el estado horario útil de [branch] en [now] (hora local por defecto).
BranchScheduleStatus branchScheduleStatus(Branch branch, {DateTime? now}) =>
    evaluateBranchSchedule(
      branch.horario,
      fallbackOpen: branch.abierta,
      now: now,
    );

/// Función pura que calcula si un local está abierto en [now] y cuándo cierra
/// o vuelve a abrir según [schedule].
///
/// - Si [schedule] es `null`, respeta [fallbackOpen] sin hora detallada.
/// - Si [schedule] está vacío, devuelve cerrado sin próxima apertura.
/// - Soporta franjas múltiples por día, cierre a medianoche (`00:00`/`24:00`)
///   y franjas que cruzan la medianoche (p. ej. `20:00`–`02:00`).
BranchScheduleStatus evaluateBranchSchedule(
  BranchSchedule? schedule, {
  required bool fallbackOpen,
  DateTime? now,
}) {
  if (schedule == null) {
    return BranchScheduleStatus(
      isOpen: fallbackOpen,
      kind: fallbackOpen
          ? BranchScheduleKind.open
          : BranchScheduleKind.closed,
    );
  }
  if (schedule.isEmpty) {
    return const BranchScheduleStatus(
      isOpen: false,
      kind: BranchScheduleKind.closed,
    );
  }

  final current = now ?? DateTime.now();
  final today = current.weekday;
  final yesterday = _shiftWeekday(today, -1);
  final nowMinutes = current.hour * 60 + current.minute;

  // 1. Franja de ayer que cruza la medianoche hacia hoy (p. ej. 20:00–02:00).
  for (final range in schedule.rangesFor(yesterday)) {
    if (range.spillsIntoNextDay && nowMinutes < range.closeMinutes) {
      final closeLabel = _resolveChainedClose(
        schedule,
        day: today,
        closeMinutes: range.closeMinutes,
      );
      return BranchScheduleStatus(
        isOpen: true,
        kind: BranchScheduleKind.openUntil,
        time: closeLabel,
      );
    }
  }

  // 2. Franjas de hoy.
  final todayRanges = schedule.rangesFor(today);
  for (final range in todayRanges) {
    if (range.spillsIntoNextDay) {
      if (nowMinutes >= range.openMinutes) {
        final nextDay = _shiftWeekday(today, 1);
        final closeLabel = _resolveChainedClose(
          schedule,
          day: nextDay,
          closeMinutes: range.closeMinutes,
        );
        return BranchScheduleStatus(
          isOpen: true,
          kind: BranchScheduleKind.openUntil,
          time: closeLabel,
        );
      }
    } else {
      final close = range.sameDayCloseMinutes;
      if (nowMinutes >= range.openMinutes && nowMinutes < close) {
        final closeLabel = _resolveChainedClose(
          schedule,
          day: today,
          closeMinutes: close,
        );
        return BranchScheduleStatus(
          isOpen: true,
          kind: BranchScheduleKind.openUntil,
          time: closeLabel,
        );
      }
    }
  }

  // 3. Cerrado ahora: buscar la próxima apertura (hoy, mañana o días siguientes).
  for (final range in todayRanges) {
    if (range.openMinutes > nowMinutes) {
      return BranchScheduleStatus(
        isOpen: false,
        kind: BranchScheduleKind.opensToday,
        time: range.openLabel,
      );
    }
  }

  for (var offset = 1; offset <= 7; offset++) {
    final targetDay = _shiftWeekday(today, offset);
    final ranges = schedule.rangesFor(targetDay);
    if (ranges.isEmpty) continue;
    final first = ranges.first;
    if (offset == 1) {
      return BranchScheduleStatus(
        isOpen: false,
        kind: BranchScheduleKind.opensTomorrow,
        time: first.openLabel,
      );
    }
    return BranchScheduleStatus(
      isOpen: false,
      kind: BranchScheduleKind.opensOnWeekday,
      time: first.openLabel,
      weekday: targetDay,
    );
  }

  return const BranchScheduleStatus(
    isOpen: false,
    kind: BranchScheduleKind.closed,
  );
}

/// Si una franja termina justo cuando empieza otra contigua (incluso en
/// medianoche `00:00`), encadena el cierre real para evitar "cierra a las 00:00"
/// cuando sigue abierto de corrido.
String _resolveChainedClose(
  BranchSchedule schedule, {
  required int day,
  required int closeMinutes,
}) {
  var currentDay = day;
  var currentClose = closeMinutes;
  // Tope de seguridad para horarios 24/7 sin fin.
  for (var steps = 0; steps < 14; steps++) {
    if (currentClose == 1440) {
      currentDay = _shiftWeekday(currentDay, 1);
      currentClose = 0;
    }
    final next = schedule
        .rangesFor(currentDay)
        .where((r) => r.openMinutes == currentClose)
        .firstOrNull;
    if (next == null) break;
    if (next.spillsIntoNextDay) {
      currentDay = _shiftWeekday(currentDay, 1);
      currentClose = next.closeMinutes;
    } else {
      currentClose = next.sameDayCloseMinutes;
    }
  }
  return ScheduleRange.formatMinutes(currentClose);
}

int _shiftWeekday(int weekday, int offset) =>
    ((weekday - 1 + offset) % 7 + 7) % 7 + 1;
