import 'package:intl/intl.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_schedule_status.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/travel_time.dart';
import 'package:sabor_politecnico/l10n/app_localizations.dart';

/// Texto traducido del estado horario útil del local:
/// - "Abierto · cierra a las 22:00"
/// - "Cerrado · abre hoy a las 18:00"
/// - "Cerrado · abre mañana a las 08:00"
/// - "Cerrado · abre el lunes a las 08:00"
/// - "Abierto" / "Cerrado" si no hay horario definido.
String branchScheduleLabel(
  AppLocalizations l10n,
  BranchScheduleStatus status,
) => switch (status.kind) {
  BranchScheduleKind.open => l10n.locationOpen,
  BranchScheduleKind.openUntil => l10n.locationOpenUntil(status.time!),
  BranchScheduleKind.closed => l10n.locationClosed,
  BranchScheduleKind.opensToday => l10n.locationClosedOpensToday(status.time!),
  BranchScheduleKind.opensTomorrow => l10n.locationClosedOpensTomorrow(
    status.time!,
  ),
  BranchScheduleKind.opensOnWeekday => l10n.locationClosedOpensOnDay(
    _weekdayLabel(l10n, status.weekday!),
    status.time!,
  ),
};

String _weekdayLabel(AppLocalizations l10n, int weekday) => switch (weekday) {
  DateTime.monday => l10n.weekdayMonday,
  DateTime.tuesday => l10n.weekdayTuesday,
  DateTime.wednesday => l10n.weekdayWednesday,
  DateTime.thursday => l10n.weekdayThursday,
  DateTime.friday => l10n.weekdayFriday,
  DateTime.saturday => l10n.weekdaySaturday,
  DateTime.sunday => l10n.weekdaySunday,
  _ => l10n.weekdayMonday,
};

/// Textos traducidos del tiempo estimado aproximado (sin API externa):
/// - [walk]: `"≈ 8 min a pie"` si es ≤ 3 km en línea recta; `null` si supera 3 km.
/// - [drive]: `"≈ 3 min en auto"` (o en horas si supera 60 min).
({String? walk, String drive}) travelTimeLabels(
  AppLocalizations l10n,
  TravelTimeEstimate estimate,
) {
  final walk = estimate.walkingMinutes == null
      ? null
      : l10n.locationEtaWalkMinutes(estimate.walkingMinutes!);
  final driveMinutes = estimate.drivingMinutes;
  final String drive;
  if (driveMinutes < 60) {
    drive = l10n.locationEtaDriveMinutes(driveMinutes);
  } else {
    final hours = driveMinutes ~/ 60;
    final minutes = driveMinutes % 60;
    drive = minutes == 0
        ? l10n.locationEtaDriveHours(hours)
        : l10n.locationEtaDriveHoursMinutes(hours, minutes);
  }
  return (walk: walk, drive: drive);
}

/// Texto principal del tiempo estimado para mostrar junto a la distancia:
/// a pie si es ≤ 3 km (junto al auto), o solo en auto si supera 3 km.
List<String> travelTimeParts(AppLocalizations l10n, double straightLineMeters) {
  final labels = travelTimeLabels(l10n, estimateTravelTime(straightLineMeters));
  return [?labels.walk, labels.drive];
}

String _ratingNumber(AppLocalizations l10n, double average) =>
    NumberFormat.decimalPatternDigits(
      locale: l10n.localeName,
      decimalDigits: 1,
    ).format(average);

/// «4,6 ★ (32)» (coma o punto según el idioma).
String branchRatingLabel(AppLocalizations l10n, double average, int count) =>
    l10n.branchRatingLabel(_ratingNumber(l10n, average), count);

/// «4,6 de 5 estrellas, 32 calificaciones» para el lector de pantalla.
String branchRatingSemantics(
  AppLocalizations l10n,
  double average,
  int count,
) => l10n.branchRatingSemantics(_ratingNumber(l10n, average), count);

/// Nombre traducido de una etiqueta de cocina; `null` si la clave no se
/// conoce (la app no la muestra).
String? cuisineTagLabel(AppLocalizations l10n, String tag) => switch (tag) {
  'mariscos' => l10n.cuisineMariscos,
  'comida_tipica' => l10n.cuisineComidaTipica,
  'parrilla' => l10n.cuisineParrilla,
  'pollo' => l10n.cuisinePollo,
  'pizza' => l10n.cuisinePizza,
  'hamburguesas' => l10n.cuisineHamburguesas,
  'comida_rapida' => l10n.cuisineComidaRapida,
  'cafeteria' => l10n.cuisineCafeteria,
  'postres' => l10n.cuisinePostres,
  'vegetariana' => l10n.cuisineVegetariana,
  'internacional' => l10n.cuisineInternacional,
  'bebidas' => l10n.cuisineBebidas,
  _ => null,
};

/// Nombres traducidos de las etiquetas conocidas, en el orden recibido.
List<String> cuisineTagLabels(AppLocalizations l10n, List<String> tags) => [
  for (final tag in tags) ?cuisineTagLabel(l10n, tag),
];
