import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';

/// Pide el código de retiro de 4 dígitos para entregar un pedido en línea
/// (RF-98). [onSubmit] intenta la entrega y devuelve el mensaje de error, o
/// `null` si salió bien (entonces el diálogo se cierra con `true`). Si el
/// servidor rechaza el código (o hay demasiados intentos) el diálogo sigue
/// abierto con el mensaje.
///
/// Con los intentos agotados ([blocked], o `blocked` en el resultado de
/// [onSubmit]) ya no pide el código: el admin de sucursal ([canBypass]) puede
/// «Entregar sin código» tras confirmar con [onBypass]; los demás roles ven
/// que deben pedirlo a un administrador.
Future<bool?> showPickupCodeDialog(
  BuildContext context, {
  required int orderId,
  required Future<PickupAttempt> Function(String code) onSubmit,
  Future<String?> Function()? onBypass,
  bool blocked = false,
  bool canBypass = false,
}) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _PickupCodeDialog(
    orderId: orderId,
    onSubmit: onSubmit,
    onBypass: onBypass,
    blocked: blocked,
    canBypass: canBypass,
  ),
);

/// Resultado de un intento de entrega con código: [error] es `null` si salió
/// bien; [blocked] indica que ya no quedan intentos (429).
class PickupAttempt {
  const PickupAttempt({this.error, this.blocked = false});

  final String? error;
  final bool blocked;
}

class _PickupCodeDialog extends StatefulWidget {
  const _PickupCodeDialog({
    required this.orderId,
    required this.onSubmit,
    required this.onBypass,
    required this.blocked,
    required this.canBypass,
  });

  final int orderId;
  final Future<PickupAttempt> Function(String code) onSubmit;
  final Future<String?> Function()? onBypass;
  final bool blocked;
  final bool canBypass;

  @override
  State<_PickupCodeDialog> createState() => _PickupCodeDialogState();
}

class _PickupCodeDialogState extends State<_PickupCodeDialog> {
  final _controller = TextEditingController();
  String? _error;
  bool _busy = false;
  late bool _blocked = widget.blocked;
  bool _confirmingBypass = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final code = _controller.text.trim();
    if (!StaffRules.isPickupCode(code)) {
      setState(() => _error = context.l10n.staffPickupCodeFormat);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final attempt = await widget.onSubmit(code);
    if (!mounted) return;
    if (attempt.error == null && !attempt.blocked) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _blocked = attempt.blocked;
        _error = attempt.blocked ? null : attempt.error;
      });
    }
  }

  Future<void> _bypass() async {
    final onBypass = widget.onBypass;
    if (_busy || onBypass == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await onBypass();
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _confirmingBypass = false;
        _error = error;
      });
    }
  }

  Widget _blockedBuild(BuildContext context) {
    final l10n = context.l10n;
    final canBypass = widget.canBypass && widget.onBypass != null;
    final message = !canBypass
        ? l10n.staffPickupCodeBlocked
        : _confirmingBypass
        ? l10n.staffPickupCodeSkipConfirm
        : l10n.staffPickupCodeBlocked;
    return AlertDialog(
      title: Text(l10n.staffPickupCodeTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message, key: const Key('pickup_code_blocked')),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('pickup_code_cancel'),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.staffPickupCodeCancel),
        ),
        if (canBypass)
          FilledButton(
            key: Key(
              _confirmingBypass
                  ? 'pickup_code_skip_accept'
                  : 'pickup_code_skip',
            ),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: _busy
                ? null
                : _confirmingBypass
                ? _bypass
                : () => setState(() => _confirmingBypass = true),
            child: Text(
              _confirmingBypass
                  ? l10n.staffPickupCodeSkipAccept
                  : l10n.staffPickupCodeSkip,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_blocked) return _blockedBuild(context);
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.staffPickupCodeTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.staffPickupCodeMessage(widget.orderId)),
            const SizedBox(height: 16),
            TextField(
              key: const Key('pickup_code_field'),
              controller: _controller,
              autofocus: true,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(letterSpacing: 8),
              decoration: InputDecoration(
                labelText: l10n.staffPickupCodeLabel,
                errorText: _error,
                errorMaxLines: 3,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('pickup_code_cancel'),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.staffPickupCodeCancel),
        ),
        FilledButton(
          key: const Key('pickup_code_confirm'),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: _busy ? null : _submit,
          child: Text(l10n.staffPickupCodeConfirm),
        ),
      ],
    );
  }
}
