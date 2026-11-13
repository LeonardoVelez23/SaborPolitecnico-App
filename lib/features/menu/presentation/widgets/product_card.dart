import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_image.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, super.key});

  final Product product;

  static String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canOrder = product.canOrder;
    return Card(
      child: Opacity(
        opacity: canOrder ? 1 : 0.55,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductImage(imagenCodigo: product.imagenCodigo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.nombre,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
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
                    Row(
                      children: [
                        Text(
                          formatPrice(product.precio),
                          style: textTheme.titleMedium?.copyWith(
                            color: context.colors.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        _StockBadge(product: product),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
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
