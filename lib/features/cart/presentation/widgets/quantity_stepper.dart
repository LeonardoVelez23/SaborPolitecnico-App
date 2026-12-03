import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';

/// Controles de cantidad de un producto: la papelera, separada, quita todas
/// las unidades de una vez; el stepper `− cantidad +` resta o suma de a una
/// (con 1 unidad, − deja 0, es decir, quita el producto).
///
/// Es un [Wrap]: si el ancho no alcanza para los tres botones de 48 dp y la
/// cantidad (tarjeta angosta de la cuadrícula o letra grande), el stepper
/// baja a una segunda línea en vez de desbordar.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.productName,
    required this.quantity,
    required this.onRemove,
    required this.onDecrease,
    required this.onIncrease,
    super.key,
  });

  final String productName;
  final int quantity;

  /// Quita todas las unidades.
  final VoidCallback? onRemove;
  final VoidCallback? onDecrease;

  /// Null cuando se llegó al tope (stock o 50 unidades).
  final VoidCallback? onIncrease;

  static const _target = BoxConstraints.tightFor(width: 48, height: 48);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        IconButton(
          key: const Key('cart_remove'),
          constraints: _target,
          tooltip: l10n.cartRemoveProduct(productName),
          onPressed: onRemove,
          color: colors.danger,
          icon: const Icon(Icons.delete_outline),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: const Key('cart_decrease'),
                constraints: _target,
                tooltip: l10n.cartDecrease,
                onPressed: onDecrease,
                icon: const Icon(Icons.remove),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 24),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    '$quantity',
                    key: const Key('cart_quantity'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              IconButton(
                key: const Key('cart_increase'),
                constraints: _target,
                tooltip: l10n.cartIncrease,
                onPressed: onIncrease,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
