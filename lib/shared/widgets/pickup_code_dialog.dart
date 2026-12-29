import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';

/// Código de retiro bien formado: exactamente 4 dígitos.
bool isValidPickupCode(String? code) =>
    code != null && RegExp(r'^\d{4}$').hasMatch(code);

/// Pide el código de retiro de 4 dígitos para entregar un pedido (RF-98, M14).
///
/// [onSubmit] o [onSubmitWithCash] intenta la entrega y devuelve un
/// [PickupAttempt]: si `error == null && !blocked && cashRequired == null`, el
/// diálogo se cierra con `true`. Si el servidor rechaza el código o cambia la
/// condición de cobro en efectivo (409 `ya_pagado` / `cobro_requerido`), el
/// diálogo sigue abierto con el mensaje y actualiza la casilla de cobro.
///
/// Con los intentos agotados ([blocked], o `blocked` en el resultado) ya no
/// pide el código: el admin de sucursal ([canBypass]) puede «Entregar sin
/// código» tras confirmar con [onBypass]; los demás roles ven [blockedMessage]
/// (o el aviso por defecto).
Future<bool?> showPickupCodeDialog(
  BuildContext context, {
  required int orderId,
  Future<PickupAttempt> Function(String code)? onSubmit,
  Future<PickupAttempt> Function(String code, {required bool cashCollected})?
  onSubmitWithCash,
  Future<String?> Function()? onBypass,
  bool blocked = false,
  bool canBypass = false,
  String? blockedMessage,
  bool requireCashConfirmation = false,
  String? cashConfirmationLabel,
}) {
  assert(
    onSubmit != null || onSubmitWithCash != null,
    'Se requiere onSubmit o onSubmitWithCash',
  );
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _PickupCodeDialog(
      orderId: orderId,
      onSubmit:
          onSubmitWithCash ??
          (code, {required cashCollected}) => onSubmit!(code),
      onBypass: onBypass,
      blocked: blocked,
      canBypass: canBypass,
      blockedMessage: blockedMessage,
      requireCashConfirmation: requireCashConfirmation,
      cashConfirmationLabel: cashConfirmationLabel,
    ),
  );
}

/// Resultado de un intento de entrega con código: [error] es `null` si salió
/// bien; [blocked] indica que ya no quedan intentos (429 / `codigo_bloqueado`);
/// [cashRequired] actualiza si se requiere confirmar cobro en efectivo (409
/// `ya_pagado` → `false`, `cobro_requerido` → `true`).
class PickupAttempt {
  const PickupAttempt({this.error, this.blocked = false, this.cashRequired});

  final String? error;
  final bool blocked;
  final bool? cashRequired;
}

class _PickupCodeDialog extends StatefulWidget {
  const _PickupCodeDialog({
    required this.orderId,
    required this.onSubmit,
    required this.onBypass,
    required this.blocked,
    required this.canBypass,
    required this.blockedMessage,
    required this.requireCashConfirmation,
    required this.cashConfirmationLabel,
  });

  final int orderId;
  final Future<PickupAttempt> Function(
    String code, {
    required bool cashCollected,
  })
  onSubmit;
  final Future<String?> Function()? onBypass;
  final bool blocked;
  final bool canBypass;
  final String? blockedMessage;
  final bool requireCashConfirmation;
  final String? cashConfirmationLabel;

  @override
  State<_PickupCodeDialog> createState() => _PickupCodeDialogState();
}

class _PickupCodeDialogState extends State<_PickupCodeDialog> {
  final _controller = TextEditingController();
  String? _error;
  String? _statusNotice;
  bool _statusNoticeIsError = false;
  bool _busy = false;
  late bool _blocked = widget.blocked;
  late bool _requireCash = widget.requireCashConfirmation;
  bool _cashConfirmed = false;
  bool _confirmingBypass = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_requireCash && !_cashConfirmed) return;
    final code = _controller.text.trim();
    if (!isValidPickupCode(code)) {
      setState(() => _error = context.l10n.staffPickupCodeFormat);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _statusNotice = null;
    });
    final attempt = await widget.onSubmit(code, cashCollected: _requireCash);
    if (!mounted) return;
    if (attempt.error == null &&
        !attempt.blocked &&
        attempt.cashRequired == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      if (attempt.blocked) {
        _blocked = true;
        _error = null;
        _statusNotice = null;
      } else if (attempt.cashRequired case final needsCash?) {
        _requireCash = needsCash;
        _cashConfirmed = false;
        _error = null;
        _statusNotice = attempt.error;
        _statusNoticeIsError = needsCash;
      } else {
        _error = attempt.error;
      }
    });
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
    final defaultBlocked = widget.blockedMessage ?? l10n.staffPickupCodeBlocked;
    final message = !canBypass
        ? defaultBlocked
        : _confirmingBypass
        ? l10n.staffPickupCodeSkipConfirm
        : defaultBlocked;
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
    final canConfirm = !_busy && (!_requireCash || _cashConfirmed);
    return AlertDialog(
      title: Text(l10n.staffPickupCodeTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.staffPickupCodeMessage(widget.orderId)),
            if (_statusNotice case final notice?) ...[
              const SizedBox(height: 12),
              if (_statusNoticeIsError)
                ErrorBanner(
                  key: const Key('pickup_code_status_notice'),
                  message: notice,
                )
              else
                InfoBanner(
                  key: const Key('pickup_code_status_notice'),
                  message: notice,
                ),
            ],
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
            if (_requireCash) ...[
              const SizedBox(height: 12),
              CheckboxListTile(
                key: const Key('pickup_code_cash_checkbox'),
                value: _cashConfirmed,
                enabled: !_busy,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(widget.cashConfirmationLabel ?? ''),
                onChanged: (value) =>
                    setState(() => _cashConfirmed = value ?? false),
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
        FilledButton(
          key: const Key('pickup_code_confirm'),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: canConfirm ? _submit : null,
          child: Text(l10n.staffPickupCodeConfirm),
        ),
      ],
    );
  }
}
