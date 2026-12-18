import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/utils/ecuador_time.dart';

/// «Hoy a las 13:30» o «Mañana a las 13:30» (hora local, formato del idioma).
///
/// Con [ecuador] las horas y los días son los de Ecuador (UTC-5), no los del
/// teléfono: así se muestra el retiro de un pedido ya hecho.
String pickupLabel(
  BuildContext context,
  DateTime pickup,
  DateTime now, {
  bool ecuador = false,
}) {
  if (ecuador) {
    pickup = inEcuador(pickup);
    now = inEcuador(now);
  }
  final l10n = context.l10n;
  final material = MaterialLocalizations.of(context);
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(pickup.year, pickup.month, pickup.day);
  final dayLabel = switch (day.difference(today).inDays) {
    0 => l10n.cartPickupToday,
    1 => l10n.cartPickupTomorrow,
    _ => material.formatShortDate(pickup),
  };
  return l10n.cartPickupWhen(
    dayLabel,
    material.formatTimeOfDay(
      TimeOfDay.fromDateTime(pickup),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    ),
  );
}
