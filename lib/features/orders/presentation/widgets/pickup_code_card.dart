import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';

/// Dígitos de [code] separados para el lector de pantalla: «4, 8, 2, 1».
String pickupCodeSpoken(String code) => code.split('').join(', ');

/// Tarjeta grande con el código de retiro (RF-98, M14): el cliente lo dice en
/// caja al retirar o se lo da al repartidor cuando recibe un pedido a
/// domicilio. Los dígitos se leen uno por uno.
class PickupCodeCard extends StatelessWidget {
  const PickupCodeCard({
    required this.code,
    this.isDelivery = false,
    super.key,
  });

  final String code;
  final bool isDelivery;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final spoken = pickupCodeSpoken(code);
    return Semantics(
      container: true,
      label: isDelivery
          ? l10n.orderDeliveryCodeSemantics(spoken)
          : l10n.orderPickupCodeSemantics(spoken),
      excludeSemantics: true,
      child: Container(
        key: const Key('order_pickup_code'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: colors.accentMuted,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: colors.accent, width: 2),
        ),
        child: Column(
          children: [
            Text(
              l10n.orderPickupCodeTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                code.split('').join(' '),
                key: const Key('order_pickup_code_digits'),
                style: textTheme.displayMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 8,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isDelivery
                  ? l10n.orderDeliveryCodeHint
                  : l10n.orderPickupCodeHint,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Línea compacta con el código para la tarjeta del pedido en curso.
class PickupCodeLine extends StatelessWidget {
  const PickupCodeLine({
    required this.code,
    this.isDelivery = false,
    super.key,
  });

  final String code;
  final bool isDelivery;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final spoken = pickupCodeSpoken(code);
    return Semantics(
      label: isDelivery
          ? l10n.orderDeliveryCodeSemantics(spoken)
          : l10n.orderPickupCodeSemantics(spoken),
      excludeSemantics: true,
      child: Row(
        key: const Key('order_card_pickup_code'),
        children: [
          Icon(Icons.pin_outlined, size: 18, color: colors.textPrimary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l10n.orderPickupCodeShort(code.split('').join(' ')),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
