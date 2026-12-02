import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';

/// Botones − cantidad + . Con 1 unidad, el − quita el producto (ícono de
/// papelera).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
    super.key,
  });

  final int quantity;
  final VoidCallback? onDecrease;

  /// Null cuando se llegó al tope (stock o 50 unidades).
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.border),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: const Key('cart_decrease'),
            // 48 × 48 dp: el mínimo táctil (compact dejaba 40).
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            tooltip: quantity <= 1 ? l10n.cartRemove : l10n.cartDecrease,
            onPressed: onDecrease,
            icon: Icon(quantity <= 1 ? Icons.delete_outline : Icons.remove),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Text(
              '$quantity',
              key: const Key('cart_quantity'),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            key: const Key('cart_increase'),
            // 48 × 48 dp: el mínimo táctil (compact dejaba 40).
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            tooltip: l10n.cartIncrease,
            onPressed: onIncrease,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
