import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';

/// Duración y motivo elegidos para pausar los pedidos.
typedef PauseChoice = ({int minutes, String? reason});

/// Hoja «Pausar pedidos»: 10, 20, 30 o 60 minutos y un motivo opcional de
/// hasta 80 caracteres (RF-100). Devuelve `null` si se cierra sin pausar.
Future<PauseChoice?> showPauseSheet(BuildContext context) =>
    showModalBottomSheet<PauseChoice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _PauseSheet(),
    );

class _PauseSheet extends StatefulWidget {
  const _PauseSheet();

  @override
  State<_PauseSheet> createState() => _PauseSheetState();
}

class _PauseSheetState extends State<_PauseSheet> {
  final _reason = TextEditingController();
  int _minutes = BranchPause.minuteOptions.first;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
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
          Text(l10n.staffPauseSheetTitle, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l10n.staffPauseSheetMessage, style: textTheme.bodyMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minutes in BranchPause.minuteOptions)
                ChoiceChip(
                  key: Key('pause_minutes_$minutes'),
                  label: Text(l10n.staffPauseMinutes(minutes)),
                  selected: _minutes == minutes,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => setState(() => _minutes = minutes),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('pause_reason'),
            controller: _reason,
            maxLength: BranchPause.maxReasonLength,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(labelText: l10n.staffPauseReasonLabel),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('pause_confirm'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () {
              final text = _reason.text.trim();
              Navigator.of(
                context,
              ).pop((minutes: _minutes, reason: text.isEmpty ? null : text));
            },
            child: Text(l10n.staffPauseConfirm),
          ),
        ],
      ),
    );
  }
}
