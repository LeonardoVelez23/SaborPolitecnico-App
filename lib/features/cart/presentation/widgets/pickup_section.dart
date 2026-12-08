import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/shared/widgets/clock_time.dart';
import 'package:sabor_politecnico/shared/widgets/pickup_label.dart';

/// Elige la hora de retiro: devuelve la hora o `null` si se canceló.
typedef PickupPicker =
    Future<DateTime?> Function(
      BuildContext context,
      DateTime now,
      DateTime? initial,
    );

/// «¿Cuándo lo retiras?»: lo antes posible (por defecto) o una hora
/// programada. Con el local cerrado, «lo antes posible» no está disponible.
class PickupSection extends StatelessWidget {
  const PickupSection({
    required this.pickupAt,
    required this.info,
    required this.now,
    required this.enabled,
    required this.onAsap,
    required this.onSchedule,
    super.key,
  });

  final DateTime? pickupAt;
  final PickupInfo info;
  final DateTime now;
  final bool enabled;
  final VoidCallback onAsap;
  final VoidCallback onSchedule;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final colors = context.colors;
    final scheduled = pickupAt;
    final minutes = info.estimatedMinutes;
    final problem = PickupRules.validate(scheduled, now: now, info: info);
    final asapAvailable = info.canAsapAt(now);
    final String detail;
    if (scheduled != null) {
      detail = l10n.cartPickupChosen(pickupLabel(context, scheduled, now));
    } else if (info.isOpenNow && info.isPausedAt(now)) {
      detail = l10n.cartPickupPausedNow(clockTime(context, info.pausedUntil!));
    } else if (!info.isOpenNow) {
      detail = l10n.cartPickupClosedNow;
    } else if (minutes != null) {
      detail = l10n.cartPickupAsapReady(minutes);
    } else {
      detail = l10n.cartPickupAsapPlain;
    }
    return Column(
      key: const Key('cart_pickup'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.cartPickupTitle, style: textTheme.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          key: const Key('cart_pickup_options'),
          emptySelectionAllowed: true,
          segments: [
            ButtonSegment(
              value: false,
              enabled: asapAvailable,
              icon: const Icon(Icons.bolt_outlined),
              label: Text(l10n.cartPickupAsap),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.schedule),
              label: Text(l10n.cartPickupSchedule),
            ),
          ],
          selected: {if (scheduled != null) true else if (asapAvailable) false},
          onSelectionChanged: !enabled
              ? null
              : (selection) {
                  if (selection.isEmpty || selection.first) {
                    // Tocar «Programar» (también si ya estaba) abre el selector.
                    onSchedule();
                  } else {
                    onAsap();
                  }
                },
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  detail,
                  key: const Key('cart_pickup_detail'),
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ),
            if (scheduled != null)
              TextButton(
                key: const Key('cart_pickup_change'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: enabled ? onSchedule : null,
                child: Text(l10n.cartPickupChange),
              ),
          ],
        ),
        if (scheduled != null && problem != null)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.message(problem),
              key: const Key('cart_pickup_problem'),
              style: textTheme.bodySmall?.copyWith(color: colors.danger),
            ),
          ),
      ],
    );
  }
}

/// Selector real: «Hoy»/«Mañana» y la hora con el reloj del sistema.
Future<DateTime?> showPickupSheet(
  BuildContext context,
  DateTime now,
  DateTime? initial,
) => showModalBottomSheet<DateTime>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _PickupSheet(now: now, initial: initial),
);

class _PickupSheet extends StatefulWidget {
  const _PickupSheet({required this.now, this.initial});

  final DateTime now;
  final DateTime? initial;

  @override
  State<_PickupSheet> createState() => _PickupSheetState();
}

class _PickupSheetState extends State<_PickupSheet> {
  late bool _tomorrow;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    final start = widget.initial ?? PickupRules.earliest(widget.now);
    _tomorrow = DateTime(
      start.year,
      start.month,
      start.day,
    ).isAfter(DateTime(widget.now.year, widget.now.month, widget.now.day));
    _time = TimeOfDay.fromDateTime(start);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final material = MaterialLocalizations.of(context);
    final timeText = material.formatTimeOfDay(
      _time,
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.cartPickupPickerTitle, style: textTheme.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            key: const Key('pickup_day'),
            segments: [
              ButtonSegment(value: false, label: Text(l10n.cartPickupToday)),
              ButtonSegment(value: true, label: Text(l10n.cartPickupTomorrow)),
            ],
            selected: {_tomorrow},
            onSelectionChanged: (s) => setState(() => _tomorrow = s.first),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('pickup_time'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: _pickTime,
            icon: const Icon(Icons.access_time),
            label: Text(l10n.cartPickupPickTime(timeText)),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.cartPickupHint,
            style: textTheme.bodySmall?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('pickup_confirm'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.of(context).pop(
              PickupRules.at(
                widget.now,
                tomorrow: _tomorrow,
                hour: _time.hour,
                minute: _time.minute,
              ),
            ),
            child: Text(l10n.cartPickupConfirm),
          ),
        ],
      ),
    );
  }
}
