import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/membership_rules.dart';

/// Textos y colores de las pantallas de restaurantes.
extension PlatformLabels on BuildContext {
  /// «Al día», «Vence en N días», «Venció hace N días» o «Sin fecha».
  String membershipLabel(Restaurant r) {
    final days = r.diasRestantes;
    return switch (r.membership) {
      MembershipStatus.sinFecha => l10n.platformMembershipNoDate,
      MembershipStatus.alDia => l10n.platformMembershipUpToDate,
      MembershipStatus.porVencer => l10n.platformMembershipDueIn(
        (days ?? 0).clamp(0, 9999),
      ),
      MembershipStatus.vencida => l10n.platformMembershipOverdue(
        (days ?? -1).abs().clamp(1, 99999),
      ),
    };
  }

  /// (texto, fondo, ícono) de la membresía; nunca el naranja brasa.
  (Color, Color, IconData) membershipStyle(MembershipStatus status) =>
      switch (status) {
        MembershipStatus.alDia => (
          colors.success,
          colors.successMuted,
          Icons.check_circle_outline,
        ),
        MembershipStatus.porVencer => (
          colors.textPrimary,
          colors.warningMuted,
          Icons.schedule,
        ),
        MembershipStatus.vencida => (
          colors.danger,
          colors.dangerMuted,
          Icons.error_outline,
        ),
        MembershipStatus.sinFecha => (
          colors.textSecondary,
          colors.bgTertiary,
          Icons.event_busy_outlined,
        ),
      };

  String filterLabel(RestaurantFilter filter) => switch (filter) {
    RestaurantFilter.all => l10n.platformFilterAll,
    RestaurantFilter.vencidas => l10n.platformFilterOverdue,
    RestaurantFilter.porVencer => l10n.platformFilterDueSoon,
    RestaurantFilter.alDia => l10n.platformFilterUpToDate,
    RestaurantFilter.sinFecha => l10n.platformFilterNoDate,
    RestaurantFilter.suspendidos => l10n.platformFilterSuspended,
  };

  String formatDay(DateTime date) =>
      MaterialLocalizations.of(this).formatCompactDate(date);
}
