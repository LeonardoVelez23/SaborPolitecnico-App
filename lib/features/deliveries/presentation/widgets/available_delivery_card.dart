import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/deliveries/domain/delivery_rules.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/widgets/delivery_labels.dart';
import 'package:sabor_politecnico/shared/widgets/note_text.dart';

/// Tarjeta de un pedido disponible para tomar (`GET /entregas` → `disponibles`).
///
/// Privacidad (RN-93): nunca muestra dirección ni teléfono e indica que se
/// verán al tomarlo.
class AvailableDeliveryCard extends StatelessWidget {
  const AvailableDeliveryCard({
    required this.order,
    required this.now,
    required this.onTake,
    this.busy = false,
    super.key,
  });

  final DeliveryOrder order;
  final DateTime now;
  final bool busy;
  final VoidCallback onTake;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final readyMinutes = DeliveryRules.readyMinutes(order, now);

    return Card(
      key: Key('delivery_available_${order.id}'),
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
                  l10n.staffOrderNumber(order.id),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (order.distanciaKm case final km?)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.bgTertiary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.route_outlined,
                          size: 15,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          context.deliveryDistanceLabel(km),
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (readyMinutes != null) ...[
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
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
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
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  formatMoney(order.total),
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.highlightText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                _PaymentTag(pagado: order.pagado, total: order.total),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.lock_outline, size: 16, color: colors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.deliveryAddressHiddenHint,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            if (order.canTake) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                key: Key('delivery_take_${order.id}'),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: busy ? null : onTake,
                icon: const Icon(Icons.delivery_dining_outlined),
                label: Text(l10n.deliveryActionTake),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PaymentTag extends StatelessWidget {
  const _PaymentTag({required this.pagado, required this.total});

  final bool pagado;
  final double total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final fg = pagado ? colors.success : colors.warning;
    final bg = pagado ? colors.successMuted : colors.warningMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            pagado ? Icons.check_circle_outline : Icons.payments_outlined,
            size: 16,
            color: fg,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              pagado
                  ? l10n.deliveryPaidBadge
                  : l10n.deliveryCollectCash(formatMoney(total)),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: pagado ? colors.success : colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
