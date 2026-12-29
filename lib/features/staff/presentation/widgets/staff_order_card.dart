import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/ecuador_time.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_labels.dart';
import 'package:sabor_politecnico/shared/widgets/clock_time.dart';

/// Pedido con sus productos, el tiempo de espera y las acciones que el rol
/// puede hacer (avanzar, cobrar, cancelar).
class StaffOrderCard extends StatelessWidget {
  const StaffOrderCard({
    required this.order,
    required this.role,
    required this.now,
    required this.onAdvance,
    this.busy = false,
    this.paymentsKnown = false,
    this.onCharge,
    this.onCancel,
    super.key,
  });

  final StaffOrder order;
  final StaffRole role;
  final DateTime now;
  final bool busy;
  final bool paymentsKnown;
  final ValueChanged<StaffOrderStatus> onAdvance;
  final VoidCallback? onCharge;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final minutes = StaffRules.elapsedMinutes(order, now);
    final (statusText, statusBg) = context.staffStatusColors(order.estado);
    final next = StaffRules.nextStatuses(order, role);
    final canCharge = onCharge != null && StaffRules.canCharge(order, role);
    final canCancel = onCancel != null && StaffRules.canCancel(order, role);

    return Card(
      key: Key('staff_order_${order.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${l10n.staffOrderNumber(order.id)} · '
                    '${context.staffPlaceLabel(order)}',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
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
                    context.staffStatusLabel(
                      order.estado,
                      fallback: order.estadoRaw,
                    ),
                    style: textTheme.labelMedium?.copyWith(
                      color: statusText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _Elapsed(
                  label: context.staffElapsedLabel(minutes),
                  urgency: order.estado.isFinal
                      ? null
                      : context.staffUrgency(minutes),
                  color: order.estado.isFinal
                      ? context.colors.textSecondary
                      : context.staffUrgencyColor(minutes),
                ),
                Text(
                  order.clienteNombre ?? l10n.staffFinalConsumer,
                  style: textTheme.bodySmall?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
            if (order.hasDelayNotice) ...[
              const SizedBox(height: 8),
              DelayNoticeTag(key: Key('staff_delay_${order.id}')),
            ],
            const SizedBox(height: 8),
            if (order.horaRetiro case final pickup?) ...[
              _PickupLine(pickup: pickup, now: now),
              const SizedBox(height: 4),
            ],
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
                    if (line.nota case final nota?)
                      _KitchenNote(
                        key: Key('staff_note_${order.id}'),
                        note: nota,
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  formatMoney(order.total),
                  style: textTheme.titleSmall?.copyWith(
                    color: context.colors.highlightText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (paymentsKnown) ...[
                  const SizedBox(width: 8),
                  Text(
                    order.isPaid ? l10n.staffPaid : l10n.staffUnpaid,
                    style: textTheme.bodySmall?.copyWith(
                      color: order.isPaid
                          ? context.colors.success
                          : context.colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
            if (order.isDelivery &&
                (order.estado == StaffOrderStatus.listo ||
                    order.estado == StaffOrderStatus.enCamino)) ...[
              const SizedBox(height: 8),
              _DeliveryDriverLine(
                key: Key('staff_delivery_driver_${order.id}'),
                order: order,
              ),
            ],
            if (next.isNotEmpty || canCharge || canCancel) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final to in next)
                    FilledButton(
                      key: Key('advance_${order.id}_${to.name}'),
                      onPressed: busy ? null : () => onAdvance(to),
                      child: Text(context.staffActionLabel(to)),
                    ),
                  if (canCharge)
                    OutlinedButton.icon(
                      key: Key('charge_${order.id}'),
                      onPressed: busy ? null : onCharge,
                      icon: const Icon(Icons.point_of_sale_outlined),
                      label: Text(l10n.staffActionCharge),
                    ),
                  if (canCancel)
                    TextButton(
                      key: Key('cancel_${order.id}'),
                      onPressed: busy ? null : onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: context.colors.danger,
                      ),
                      child: Text(l10n.staffActionCancel),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Estado del repartidor para pedidos a domicilio listos o en camino (M14).
class _DeliveryDriverLine extends StatelessWidget {
  const _DeliveryDriverLine({required this.order, super.key});

  final StaffOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final String label;
    if (order.repartidorNombre case final name?) {
      label = l10n.staffDriverAssigned(name);
    } else if (order.repartidorId != null) {
      label = l10n.staffDriverAssignedGeneric;
    } else {
      label = l10n.staffWaitingDriver;
    }
    return Row(
      children: [
        Icon(
          Icons.delivery_dining_outlined,
          size: 18,
          color: colors.textSecondary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// «Retira a las 13:30» (con el día si no es hoy).
class _PickupLine extends StatelessWidget {
  const _PickupLine({required this.pickup, required this.now});

  final DateTime pickup;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    // Hora y día de Ecuador, no los del teléfono.
    final time = clockTime(context, pickup);
    final local = inEcuador(pickup);
    final today = inEcuador(now);
    final sameDay =
        local.year == today.year &&
        local.month == today.month &&
        local.day == today.day;
    final text = sameDay
        ? l10n.staffPickupAt(time)
        : l10n.staffPickupAtDay(material.formatShortDate(local), time);
    return Row(
      key: const Key('staff_pickup'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.schedule, size: 18, color: context.colors.textPrimary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Nota del cliente para la cocina, destacada: ícono, fondo de advertencia y
/// «Nota: …» para el lector de pantalla.
class _KitchenNote extends StatelessWidget {
  const _KitchenNote({required this.note, super.key});

  final String note;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.staffNoteLabel(note);
    final colors = context.colors;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.only(top: 2, bottom: 4, left: 16),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: colors.warningMuted,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.sticky_note_2_outlined, size: 18, color: colors.warning),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiempo de espera; si el pedido se demora suma ícono y "Demorado" o
/// "Urgente", no solo el color (A11Y-05).
class _Elapsed extends StatelessWidget {
  const _Elapsed({required this.label, required this.color, this.urgency});

  final String label;
  final Color color;
  final (IconData, String)? urgency;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600);
    final urgency = this.urgency;
    if (urgency == null) return Text(label, style: style);
    final (icon, text) = urgency;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(child: Text('$label · $text', style: style)),
      ],
    );
  }
}

/// «Demorado»: el pedido sigue sin confirmar tras el aviso al local (RF-102).
/// Texto e ícono, no solo color, con semántica para el lector de pantalla.
class DelayNoticeTag extends StatelessWidget {
  const DelayNoticeTag({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Semantics(
      label: l10n.staffDelayNoticeSemantics,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: colors.warningMuted,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hourglass_top, size: 16, color: colors.warning),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                l10n.staffDelayNoticeTag,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.warning,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
