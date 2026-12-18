import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/suspend_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_labels.dart';

/// Meses que se pueden renovar de una vez.
const renewalMonths = [1, 3, 6, 12];

/// Elige cuántos meses renovar mostrando la fecha resultante. `null` si se
/// cancela.
///
/// [note] explica qué pasa con la suspensión al renovar (solo si lo está).
Future<int?> showRenewSheet(
  BuildContext context, {
  required DateTime? Function(int months) preview,
  String? note,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _RenewSheet(preview: preview, note: note),
);

class _RenewSheet extends StatefulWidget {
  const _RenewSheet({required this.preview, this.note});

  final DateTime? Function(int months) preview;
  final String? note;

  @override
  State<_RenewSheet> createState() => _RenewSheetState();
}

class _RenewSheetState extends State<_RenewSheet> {
  int _months = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final result = widget.preview(_months);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.platformRenewTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final months in renewalMonths)
                  ChoiceChip(
                    key: Key('renew_$months'),
                    label: Text(l10n.platformRenewMonths(months)),
                    selected: _months == months,
                    onSelected: (_) => setState(() => _months = months),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (result != null)
              Text(
                l10n.platformRenewResult(context.formatDay(result)),
                key: const Key('renew_result'),
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            if (widget.note case final note?) ...[
              const SizedBox(height: 8),
              Text(
                note,
                key: const Key('renew_note'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  key: const Key('renew_confirm'),
                  onPressed: () => Navigator.pop(context, _months),
                  child: Text(l10n.platformRenewConfirm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Decisión del cambio de vencimiento: una fecha o quitarla.
class ExpiryChoice {
  const ExpiryChoice.set(DateTime this.date);
  const ExpiryChoice.remove() : date = null;

  final DateTime? date;
}

/// Cambiar el vencimiento: elegir una fecha o quitarla. `null` si se cancela.
Future<ExpiryChoice?> showExpirySheet(
  BuildContext context, {
  required DateTime? current,
  required DateTime today,
}) => showModalBottomSheet<ExpiryChoice>(
  context: context,
  showDragHandle: true,
  builder: (sheetContext) {
    final l10n = sheetContext.l10n;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.platformExpiryTitle,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
            ),
          ),
          ListTile(
            key: const Key('expiry_pick'),
            minTileHeight: 56,
            leading: const Icon(Icons.event),
            title: Text(l10n.platformActionChangeExpiry),
            onTap: () async {
              final picked = await showDatePicker(
                context: sheetContext,
                initialDate: current ?? today,
                firstDate: DateTime(today.year - 2),
                lastDate: DateTime(today.year + 10, 12, 31),
              );
              if (picked != null && sheetContext.mounted) {
                Navigator.pop(sheetContext, ExpiryChoice.set(picked));
              }
            },
          ),
          if (current != null)
            ListTile(
              key: const Key('expiry_remove'),
              minTileHeight: 56,
              leading: Icon(
                Icons.event_busy_outlined,
                color: sheetContext.colors.danger,
              ),
              title: Text(l10n.platformExpiryRemove),
              onTap: () =>
                  Navigator.pop(sheetContext, const ExpiryChoice.remove()),
            ),
        ],
      ),
    );
  },
);

/// Motivo de la suspensión (opcional). `null` si se cancela; el texto vacío
/// significa sin motivo.
Future<String?> showSuspendSheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _SuspendSheet(),
    );

class _SuspendSheet extends StatefulWidget {
  const _SuspendSheet();

  @override
  State<_SuspendSheet> createState() => _SuspendSheetState();
}

class _SuspendSheetState extends State<_SuspendSheet> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = [
      l10n.platformReasonExpired,
      l10n.platformReasonUnpaid,
      l10n.platformReasonBreach,
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.platformSuspendTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.platformSuspendMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final text in suggestions)
                  ActionChip(
                    label: Text(text),
                    onPressed: () => setState(() => _reason.text = text),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('suspend_reason'),
              controller: _reason,
              maxLength: SuspendRestaurantUseCase.maxReasonLength,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(
                labelText: l10n.platformSuspendReasonLabel,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  key: const Key('suspend_confirm'),
                  style: FilledButton.styleFrom(
                    backgroundColor: context.colors.danger,
                    foregroundColor: context.colors.onDanger,
                  ),
                  onPressed: () => Navigator.pop(context, _reason.text.trim()),
                  child: Text(l10n.platformSuspendConfirm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Confirma la reactivación.
Future<bool> confirmReactivate(BuildContext context, String name) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.platformReactivateTitle(name)),
      content: Text(l10n.platformReactivateMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('reactivate_confirm'),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.platformReactivateConfirm),
        ),
      ],
    ),
  );
  return result ?? false;
}
