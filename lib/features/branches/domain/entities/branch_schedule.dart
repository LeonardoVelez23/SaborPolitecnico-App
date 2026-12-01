import 'package:equatable/equatable.dart';

/// Franja horaria dentro de un día (`HH:MM` a `HH:MM`, hora local).
///
/// Si [closeMinutes] es menor que [openMinutes] (p. ej. `20:00`–`02:00`) o es
/// `0` con [openMinutes] > `0` (`18:00`–`00:00`), la franja cruza o termina en
/// la medianoche del día siguiente.
class ScheduleRange extends Equatable {
  const ScheduleRange({
    required this.openMinutes,
    required this.closeMinutes,
  });

  /// Minutos desde las 00:00 (`0..1439`).
  final int openMinutes;

  /// Minutos desde las 00:00 (`0..1440`). `1440` equivale a `24:00` (`00:00`).
  final int closeMinutes;

  /// Verdadero si la franja continúa después de las 00:00 del día siguiente
  /// (p. ej. `22:00`–`02:00`). No incluye un cierre exacto a medianoche
  /// (`18:00`–`00:00`), que termina justo al iniciar el día siguiente.
  bool get spillsIntoNextDay => closeMinutes > 0 && closeMinutes < openMinutes;

  /// Cierre efectivo en el mismo día (`1440` si cierra a medianoche `00:00`).
  int get sameDayCloseMinutes =>
      closeMinutes == 0 || closeMinutes == 1440 ? 1440 : closeMinutes;

  String get openLabel => formatMinutes(openMinutes);

  String get closeLabel => formatMinutes(closeMinutes % 1440);

  /// Intenta leer `["07:00", "16:00"]`. Devuelve `null` si el formato es
  /// inválido o tiene duración cero.
  static ScheduleRange? tryParse(Object? raw) {
    if (raw is! List || raw.length != 2) return null;
    final open = _parseMinutes(raw[0], allow24: false);
    final close = _parseMinutes(raw[1], allow24: true);
    if (open == null || close == null) return null;
    // Misma hora de apertura y cierre (salvo 00:00–24:00) no define franja.
    if (open == close) return null;
    return ScheduleRange(openMinutes: open, closeMinutes: close);
  }

  static int? _parseMinutes(Object? value, {required bool allow24}) {
    if (value is! String) return null;
    final match = _timePattern.firstMatch(value.trim());
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (minute < 0 || minute > 59) return null;
    if (hour == 24 && minute == 0 && allow24) return 1440;
    if (hour < 0 || hour > 23) return null;
    return hour * 60 + minute;
  }

  static final RegExp _timePattern = RegExp(r'^(\d{1,2}):(\d{2})$');

  static String formatMinutes(int minutes) {
    final normalized = minutes % 1440;
    final hh = (normalized ~/ 60).toString().padLeft(2, '0');
    final mm = (normalized % 60).toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  List<Object?> get props => [openMinutes, closeMinutes];
}

/// Horario semanal de una sucursal leído del JSONB `horario` del backend:
/// `{"lunes": [["07:00", "16:00"]], ...}` (hora local).
class BranchSchedule extends Equatable {
  const BranchSchedule(this.days);

  /// Franjas ordenadas por hora de apertura, indexadas por [DateTime.weekday]
  /// (`1` = lunes .. `7` = domingo).
  final Map<int, List<ScheduleRange>> days;

  bool get isEmpty => days.values.every((ranges) => ranges.isEmpty);

  List<ScheduleRange> rangesFor(int weekday) => days[weekday] ?? const [];

  /// Parsea el JSONB del backend. Devuelve `null` si [json] es `null` o no es
  /// un mapa (en cuyo caso no hay restricción de horario conocida).
  static BranchSchedule? fromJson(Object? json) {
    if (json is! Map) return null;
    final parsed = <int, List<ScheduleRange>>{};
    for (final entry in json.entries) {
      final weekday = _parseWeekday(entry.key);
      if (weekday == null) continue;
      final rawRanges = entry.value;
      if (rawRanges is! List) continue;
      final ranges = <ScheduleRange>[
        for (final item in rawRanges) ?ScheduleRange.tryParse(item),
      ]..sort((a, b) => a.openMinutes.compareTo(b.openMinutes));
      if (ranges.isNotEmpty) {
        parsed[weekday] = List.unmodifiable(ranges);
      }
    }
    return BranchSchedule(Map.unmodifiable(parsed));
  }

  static int? _parseWeekday(Object? key) {
    if (key is! String) return null;
    final normalized = key
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
    return switch (normalized) {
      'lunes' || 'monday' => DateTime.monday,
      'martes' || 'tuesday' => DateTime.tuesday,
      'miercoles' || 'wednesday' => DateTime.wednesday,
      'jueves' || 'thursday' => DateTime.thursday,
      'viernes' || 'friday' => DateTime.friday,
      'sabado' || 'saturday' => DateTime.saturday,
      'domingo' || 'sunday' => DateTime.sunday,
      _ => null,
    };
  }

  @override
  List<Object?> get props => [days];
}
