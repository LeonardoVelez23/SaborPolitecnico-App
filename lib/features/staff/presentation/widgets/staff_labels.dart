import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';

/// Textos y colores de las pantallas del personal.
extension StaffLabels on BuildContext {
  String staffStatusLabel(StaffOrderStatus status, {String? fallback}) =>
      switch (status) {
        StaffOrderStatus.solicitado => l10n.orderStatusSolicitado,
        StaffOrderStatus.confirmado => l10n.orderStatusConfirmado,
        StaffOrderStatus.enPreparacion => l10n.orderStatusEnPreparacion,
        StaffOrderStatus.listo => l10n.staffStatusReady,
        StaffOrderStatus.enCamino => l10n.orderStatusEnCamino,
        StaffOrderStatus.entregado => l10n.orderStatusEntregado,
        StaffOrderStatus.cancelado => l10n.orderStatusCancelado,
        StaffOrderStatus.desconocido =>
          fallback != null && fallback.isNotEmpty
              ? fallback
              : l10n.orderStatusUnknown,
      };

  /// Texto del botón que lleva un pedido a [to].
  String staffActionLabel(StaffOrderStatus to) => switch (to) {
    StaffOrderStatus.confirmado => l10n.staffActionConfirm,
    StaffOrderStatus.enPreparacion => l10n.staffActionStartPreparing,
    StaffOrderStatus.listo => l10n.staffActionReady,
    StaffOrderStatus.entregado => l10n.staffActionDeliver,
    _ => staffStatusLabel(to),
  };

  String staffMethodLabel(StaffPaymentMethod method) => switch (method) {
    StaffPaymentMethod.efectivo => l10n.paymentEfectivo,
    StaffPaymentMethod.tarjeta => l10n.paymentTarjeta,
    StaffPaymentMethod.transferencia => l10n.paymentTransferencia,
  };

  String staffRoleLabel(StaffRole role) => switch (role) {
    StaffRole.superadmin => l10n.staffRoleSuperadmin,
    StaffRole.adminRestaurante => l10n.staffRoleAdminRestaurante,
    StaffRole.admin => l10n.staffRoleAdmin,
    StaffRole.cajero => l10n.staffRoleCajero,
    StaffRole.empleado => l10n.staffRoleEmpleado,
    StaffRole.cocinero => l10n.staffRoleCocinero,
    StaffRole.mesero => l10n.staffRoleMesero,
    StaffRole.repartidor => l10n.staffRoleRepartidor,
  };

  /// Dónde se atiende: la mesa, "Domicilio", "En línea" o "En caja".
  String staffPlaceLabel(StaffOrder order) {
    if (order.mesa case final mesa?) return mesa.nombre;
    return switch (order.modalidad) {
      StaffOrderModality.domicilio => l10n.staffDelivery,
      StaffOrderModality.enLinea => l10n.staffOnline,
      StaffOrderModality.presencial => l10n.staffCounter,
      StaffOrderModality.desconocida =>
        order.modalidadRaw != null && order.modalidadRaw!.isNotEmpty
            ? order.modalidadRaw!
            : l10n.orderModalityUnknown,
    };
  }

  String staffElapsedLabel(int minutes) {
    if (minutes < 1) return l10n.staffElapsedNow;
    if (minutes < 60) return l10n.staffElapsedMinutes(minutes);
    return l10n.staffElapsedHours(minutes ~/ 60, minutes % 60);
  }

  /// (texto, fondo) del estado.
  (Color, Color) staffStatusColors(StaffOrderStatus status) => switch (status) {
    StaffOrderStatus.solicitado ||
    StaffOrderStatus.confirmado ||
    StaffOrderStatus.enCamino => (colors.info, colors.infoMuted),
    StaffOrderStatus.enPreparacion => (colors.textPrimary, colors.warningMuted),
    StaffOrderStatus.listo ||
    StaffOrderStatus.entregado => (colors.success, colors.successMuted),
    StaffOrderStatus.cancelado => (colors.danger, colors.dangerMuted),
    StaffOrderStatus.desconocido => (colors.textSecondary, colors.bgTertiary),
  };

  /// Ícono y texto de la demora (20 y 40 min), para no depender solo del
  /// color (A11Y-05). Null si el pedido aún va a tiempo.
  (IconData, String)? staffUrgency(int minutes) {
    if (minutes >= 40) return (Icons.priority_high, l10n.staffUrgent);
    if (minutes >= 20) return (Icons.schedule, l10n.staffDelayed);
    return null;
  }

  /// Color del tiempo de espera de un pedido en curso (20 y 40 min).
  Color staffUrgencyColor(int minutes) {
    if (minutes >= 40) return colors.danger;
    if (minutes >= 20) return colors.warning;
    return colors.textSecondary;
  }
}
