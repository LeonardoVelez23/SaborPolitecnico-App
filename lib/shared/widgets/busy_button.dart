import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';

/// Botón principal que muestra un indicador mientras [busy] es true.
///
/// Mientras está ocupado, el lector de pantalla oye "[label], cargando".
class BusyButton extends StatelessWidget {
  const BusyButton({
    required this.label,
    required this.onPressed,
    this.busy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
    if (!busy) return button;
    return Semantics(
      button: true,
      enabled: false,
      label: '$label, ${context.l10n.loading}',
      excludeSemantics: true,
      child: button,
    );
  }
}
