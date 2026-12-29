import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

/// Textos y colores de los estados de pedidos y pagos.
extension OrderLabels on BuildContext {
  String orderStatusLabel(
    OrderStatus status, {
    OrderModality? modality,
    String? fallback,
  }) => switch (status) {
    OrderStatus.solicitado => l10n.orderStatusSolicitado,
    OrderStatus.confirmado => l10n.orderStatusConfirmado,
    OrderStatus.enPreparacion => l10n.orderStatusEnPreparacion,
    OrderStatus.listo =>
      modality == OrderModality.domicilio
          ? l10n.orderStatusListoDelivery
          : l10n.orderStatusListo,
    OrderStatus.enCamino => l10n.orderStatusEnCamino,
    OrderStatus.entregado => l10n.orderStatusEntregado,
    OrderStatus.cancelado => l10n.orderStatusCancelado,
    OrderStatus.desconocido =>
      fallback != null && fallback.isNotEmpty
          ? fallback
          : l10n.orderStatusUnknown,
  };

  String orderModalityLabel(OrderModality modality, {String? fallback}) =>
      switch (modality) {
        OrderModality.enLinea => l10n.cartModeOnline,
        OrderModality.presencial => l10n.cartModeInPerson,
        OrderModality.domicilio => l10n.cartModeDelivery,
        OrderModality.desconocida =>
          fallback != null && fallback.isNotEmpty
              ? fallback
              : l10n.orderModalityUnknown,
      };

  String paymentStatusLabel(PaymentStatus status) => switch (status) {
    PaymentStatus.pendiente => l10n.paymentPendiente,
    PaymentStatus.aprobado => l10n.paymentAprobado,
    PaymentStatus.rechazado => l10n.paymentRechazado,
    PaymentStatus.reembolsado => l10n.paymentReembolsado,
  };

  String paymentMethodLabel(PaymentMethod method) => switch (method) {
    PaymentMethod.efectivo => l10n.paymentEfectivo,
    PaymentMethod.tarjeta => l10n.paymentTarjeta,
    PaymentMethod.transferencia => l10n.paymentTransferencia,
  };

  /// "13 nov 2026, 12:05" según el idioma.
  String orderDateTime(DateTime date) {
    final material = MaterialLocalizations.of(this);
    return '${material.formatMediumDate(date)}, '
        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
  }

  /// (texto, fondo) del estado de un pago.
  (Color, Color) paymentStatusColors(PaymentStatus status) => switch (status) {
    PaymentStatus.aprobado => (colors.success, colors.successMuted),
    PaymentStatus.pendiente => (colors.textPrimary, colors.warningMuted),
    PaymentStatus.reembolsado => (colors.info, colors.infoMuted),
    PaymentStatus.rechazado => (colors.danger, colors.dangerMuted),
  };

  /// (texto, fondo) del estado.
  (Color, Color) orderStatusColors(OrderStatus status) => switch (status) {
    OrderStatus.solicitado ||
    OrderStatus.confirmado ||
    OrderStatus.enCamino => (colors.info, colors.infoMuted),
    OrderStatus.enPreparacion => (colors.textPrimary, colors.warningMuted),
    OrderStatus.listo ||
    OrderStatus.entregado => (colors.success, colors.successMuted),
    OrderStatus.cancelado => (colors.danger, colors.dangerMuted),
    OrderStatus.desconocido => (colors.textSecondary, colors.bgTertiary),
  };
}

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({
    required this.status,
    this.modality,
    this.fallbackLabel,
    super.key,
  });

  final OrderStatus status;
  final OrderModality? modality;
  final String? fallbackLabel;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = context.orderStatusColors(status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          context.orderStatusLabel(
            status,
            modality: modality,
            fallback: fallbackLabel,
          ),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class PaymentStatusChip extends StatelessWidget {
  const PaymentStatusChip({required this.status, super.key});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = context.paymentStatusColors(status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          context.paymentStatusLabel(status),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
