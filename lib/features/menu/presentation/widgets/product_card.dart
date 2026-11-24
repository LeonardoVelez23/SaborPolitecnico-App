import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/shared/widgets/product_image.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, this.action, super.key});

  final Product product;

  /// Control para pedirlo (p. ej. "Agregar" al carrito); solo se muestra si
  /// el producto se puede pedir.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canOrder = product.canOrder;
    // Agotado: solo la foto se atenúa; los textos pasan a textSecondary y
    // conservan ≥4,5:1 (una Opacity sobre todo bajaba a 2,5–3,4:1).
    final mutedText = canOrder ? null : context.colors.textSecondary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (canOrder)
              ProductImage(imagenCodigo: product.imagenCodigo)
            else
              Opacity(
                opacity: 0.45,
                child: ProductImage(imagenCodigo: product.imagenCodigo),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.nombre,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: mutedText,
                    ),
                  ),
                  if (product.descripcion case final descripcion?) ...[
                    const SizedBox(height: 2),
                    Text(
                      descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  // Precio a la izquierda y stock a la derecha; con letra
                  // grande o pantalla angosta, el stock baja de línea.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        formatMoney(product.precio),
                        style: textTheme.titleMedium?.copyWith(
                          color: mutedText ?? context.colors.highlightText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _StockBadge(product: product),
                    ],
                  ),
                  if (action case final action? when canOrder) ...[
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: action),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final (text, color, background) = product.canOrder
        ? (
            product.stock <= 5
                ? context.l10n.productLeft(product.stock)
                : context.l10n.productAvailable,
            product.stock <= 5
                ? context.colors.textPrimary
                : context.colors.success,
            product.stock <= 5
                ? context.colors.warningMuted
                : context.colors.successMuted,
          )
        : (
            context.l10n.productSoldOut,
            context.colors.danger,
            context.colors.dangerMuted,
          );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
