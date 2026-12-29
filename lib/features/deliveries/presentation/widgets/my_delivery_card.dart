import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/deliveries/domain/delivery_rules.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/widgets/delivery_labels.dart';
import 'package:sabor_politecnico/shared/widgets/note_text.dart';

/// Tarjeta de una entrega asignada al repartidor (`GET /entregas` → `mias`).
class MyDeliveryCard extends StatelessWidget {
  const MyDeliveryCard({
    required this.order,
    required this.now,
    required this.onDirections,
    required this.onCall,
    required this.onStartRoute,
    required this.onComplete,
    this.busy = false,
    super.key,
  });

  final DeliveryOrder order;
  final DateTime now;
  final bool busy;
  final VoidCallback onDirections;
  final VoidCallback onCall;
  final VoidCallback onStartRoute;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final (statusFg, statusBg) = context.deliveryStatusColors(order.estado);
    final hasPhone = DeliveryRules.hasCallablePhone(order.cliente?.telefono);
    final readyMinutes = DeliveryRules.readyMinutes(order, now);

    return Card(
      key: Key('delivery_mine_${order.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  order.distanciaKm != null
                      ? '${l10n.staffOrderNumber(order.id)} · '
                            '${context.deliveryDistanceLabel(order.distanciaKm!)}'
                      : l10n.staffOrderNumber(order.id),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    context.deliveryStatusLabel(
                      order.estado,
                      fallback: order.estadoRaw,
                    ),
                    style: textTheme.labelMedium?.copyWith(
                      color: statusFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (order.estado == DeliveryStatus.listo &&
                readyMinutes != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: colors.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      context.deliveryReadyElapsedLabel(readyMinutes),
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (order.cliente case final cliente?
                when cliente.nombre.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      cliente.nombre,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (order.direccion case final address?) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (address.alias.isNotEmpty)
                          Text(
                            address.alias,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (address.calle.isNotEmpty)
                          Text(address.calle, style: textTheme.bodyMedium),
                        if (address.referencia case final ref?)
                          Text(
                            ref,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            if (order.direccion != null || hasPhone) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (order.direccion != null)
                    OutlinedButton.icon(
                      key: Key('delivery_directions_${order.id}'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 44),
                      ),
                      onPressed: onDirections,
                      icon: const Icon(Icons.directions_outlined, size: 18),
                      label: Text(l10n.deliveryActionDirections),
                    ),
                  if (hasPhone)
                    OutlinedButton.icon(
                      key: Key('delivery_call_${order.id}'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 44),
                      ),
                      onPressed: onCall,
                      icon: const Icon(Icons.call_outlined, size: 18),
                      label: Text(l10n.deliveryActionCall),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            for (final line in order.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${line.cantidad} × ${line.nombre}',
                      style: textTheme.bodyLarge,
                    ),
                    if (line.nota case final nota?) NoteText(note: nota),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            if (order.requiresCashCollection)
              Container(
                key: Key('delivery_cash_due_${order.id}'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.warningMuted,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: colors.warning),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.payments_outlined,
                      size: 20,
                      color: colors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.deliveryCollectCash(formatMoney(order.total)),
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    formatMoney(order.total),
                    style: textTheme.titleSmall?.copyWith(
                      color: colors.highlightText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: colors.success,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.deliveryPaidBadge,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            if (order.canStartRoute || order.canDeliver) ...[
              const SizedBox(height: 12),
              if (order.canStartRoute)
                FilledButton.icon(
                  key: Key('delivery_start_${order.id}'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: busy ? null : onStartRoute,
                  icon: const Icon(Icons.two_wheeler_outlined),
                  label: Text(l10n.deliveryActionStartRoute),
                ),
              if (order.canDeliver)
                FilledButton.icon(
                  key: Key('delivery_complete_${order.id}'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: busy ? null : onComplete,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(l10n.deliveryActionComplete),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
