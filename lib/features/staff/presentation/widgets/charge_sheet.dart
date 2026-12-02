import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_labels.dart';

/// Hoja de cobro en caja (RF-59): método, referencia y total. [onCharge]
/// devuelve `null` si se registró (la hoja se cierra) o el error a mostrar.
Future<void> showChargeSheet(
  BuildContext context, {
  required StaffOrder order,
  required Future<String?> Function(StaffPaymentMethod method, String reference)
  onCharge,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _ChargeSheet(order: order, onCharge: onCharge),
);

class _ChargeSheet extends StatefulWidget {
  const _ChargeSheet({required this.order, required this.onCharge});

  final StaffOrder order;
  final Future<String?> Function(StaffPaymentMethod method, String reference)
  onCharge;

  @override
  State<_ChargeSheet> createState() => _ChargeSheetState();
}

class _ChargeSheetState extends State<_ChargeSheet> {
  final _reference = TextEditingController();
  late StaffPaymentMethod _method =
      widget.order.payment?.metodo ?? StaffPaymentMethod.efectivo;
  bool _sending = false;
  bool _showError = false;
  String? _error;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  bool get _missingReference =>
      StaffRules.referenceRequired(_method) && _reference.text.trim().isEmpty;

  Future<void> _submit() async {
    if (_missingReference) {
      setState(() => _showError = true);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await widget.onCharge(_method, _reference.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _sending = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final required = StaffRules.referenceRequired(_method);
    // Con letra ×2 o el teclado abierto no cabe: se desplaza (UX-22).
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.staffChargeTitle(widget.order.id),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(l10n.staffChargeMethod),
            const SizedBox(height: 8),
            SegmentedButton<StaffPaymentMethod>(
              segments: [
                for (final m in StaffPaymentMethod.values)
                  ButtonSegment(
                    value: m,
                    label: Text(context.staffMethodLabel(m)),
                  ),
              ],
              selected: {_method},
              onSelectionChanged: _sending
                  ? null
                  : (value) => setState(() {
                      _method = value.first;
                      _showError = false;
                    }),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('charge_reference'),
              controller: _reference,
              enabled: !_sending,
              textInputAction: TextInputAction.done,
              onChanged: (_) {
                if (_showError) setState(() => _showError = false);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: required
                    ? l10n.staffChargeReference
                    : l10n.staffChargeReferenceOptional,
                errorText: _showError && _missingReference
                    ? l10n.message(MessageCode.paymentReferenceRequired)
                    : null,
              ),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(
                error,
                key: const Key('charge_error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('charge_confirm'),
              onPressed: _sending ? null : _submit,
              child: _sending
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      l10n.staffChargeConfirm(formatMoney(widget.order.total)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
