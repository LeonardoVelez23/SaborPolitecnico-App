import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/shared/widgets/product_image.dart';

/// Producto en formato de lista: se usa en pantallas angostas (≤360 dp) y
/// con letra grande, donde la cuadrícula no cabe.
class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    this.action,
    this.favoriteButton,
    super.key,
  });

  final Product product;

  /// Control para pedirlo (p. ej. "Agregar" al carrito); solo se muestra si
  /// el producto se puede pedir.
  final Widget? action;

  /// Botón opcional para guardar o quitar el producto de favoritos.
  final Widget? favoriteButton;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canOrder = product.canOrder;
    // Agotado: solo la foto se atenúa; los textos pasan a textSecondary y
    // conservan ≥4,5:1 (una Opacity sobre todo bajaba a 2,5–3,4:1).
    final mutedText = canOrder ? null : context.colors.textSecondary;
    final image = ProductImage(
      imagenCodigo: product.imagenCodigo,
      imageUrl: product.imageUrl,
      semanticLabel: product.nombre,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (canOrder) image else Opacity(opacity: 0.45, child: image),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.nombre,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: mutedText,
                          ),
                        ),
                      ),
                      ?favoriteButton,
                    ],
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
                      StockBadge(product: product),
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

/// Estado del producto en texto (no solo color): disponible, quedan pocos
/// o agotado.
class StockBadge extends StatelessWidget {
  const StockBadge({required this.product, super.key});

  final Product product;

  /// Texto del estado, también para el lector de pantalla.
  static String labelOf(BuildContext context, Product product) =>
      !product.canOrder
      ? context.l10n.productSoldOut
      : product.stock <= 5
      ? context.l10n.productLeft(product.stock)
      : context.l10n.productAvailable;

  @override
  Widget build(BuildContext context) {
    final (color, background) = !product.canOrder
        ? (context.colors.danger, context.colors.dangerMuted)
        : product.stock <= 5
        ? (context.colors.textPrimary, context.colors.warningMuted)
        : (context.colors.success, context.colors.successMuted);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        labelOf(context, product),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
