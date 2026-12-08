import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';

/// «Hoy a las 13:30» o «Mañana a las 13:30» (hora local, formato del idioma).
String pickupLabel(BuildContext context, DateTime pickup, DateTime now) {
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
