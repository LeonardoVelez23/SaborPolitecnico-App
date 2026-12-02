import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';

/// Diálogo de confirmación al cambiar de sucursal con productos en el carrito
/// de otra sucursal (RF-39).
Future<bool> showBranchSwitchDialog(BuildContext context) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.branchSwitchTitle),
      content: Text(l10n.branchSwitchMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.branchSwitchConfirm),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
