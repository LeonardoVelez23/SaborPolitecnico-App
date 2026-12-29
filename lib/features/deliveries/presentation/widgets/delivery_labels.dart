import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';

/// Textos y colores de la pantalla «Entregas» del repartidor.
extension DeliveryLabels on BuildContext {
  String deliveryStatusLabel(DeliveryStatus status, {String? fallback}) =>
      switch (status) {
        DeliveryStatus.listo => l10n.staffStatusReady,
        DeliveryStatus.enCamino => l10n.orderStatusEnCamino,
        DeliveryStatus.desconocido =>
          fallback != null && fallback.isNotEmpty
              ? fallback
              : l10n.orderStatusUnknown,
      };

  (Color, Color) deliveryStatusColors(DeliveryStatus status) =>
      switch (status) {
        DeliveryStatus.listo => (colors.success, colors.successMuted),
        DeliveryStatus.enCamino => (colors.info, colors.infoMuted),
        DeliveryStatus.desconocido => (colors.textSecondary, colors.bgTertiary),
      };

  /// Formatea la distancia en km o metros según corresponda.
  String deliveryDistanceLabel(double km) {
    if (km < 1) {
      final meters = (km * 1000 / 10).round() * 10;
      return l10n.deliveryDistanceMeters(meters < 10 ? 10 : meters);
    }
    final formatted = NumberFormat.decimalPatternDigits(
      locale: l10n.localeName,
      decimalDigits: km < 100 ? 1 : 0,
    ).format(km);
    return l10n.deliveryDistanceKm(formatted);
  }

  /// «Listo hace un momento», «Listo hace 6 min» o «Listo hace 1 h 5 min».
  String deliveryReadyElapsedLabel(int minutes) {
    if (minutes < 1) return l10n.deliveryReadyNow;
    if (minutes < 60) return l10n.deliveryReadyMinutes(minutes);
    return l10n.deliveryReadyHours(minutes ~/ 60, minutes % 60);
  }
}
