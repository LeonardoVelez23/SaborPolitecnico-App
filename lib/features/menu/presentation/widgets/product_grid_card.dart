import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_card.dart';
import 'package:sabor_politecnico/shared/widgets/product_image.dart';

/// Tarjeta del menú en cuadrícula: foto grande arriba y, debajo, sobre la
/// superficie de la tarjeta (nunca sobre la foto), el nombre, el precio, el
/// estado y el botón para pedirlo. No tiene alto fijo: crece con el texto.
class ProductGridCard extends StatelessWidget {
  const ProductGridCard({
    required this.product,
    required this.imageSize,
    this.action,
    this.favoriteButton,
    super.key,
  });

  final Product product;

  /// Lado de la foto cuadrada (el ancho útil de la tarjeta).
  final double imageSize;

  /// Control para pedirlo; solo se muestra si el producto se puede pedir.
  final Widget? action;

  /// Botón opcional para guardar o quitar el producto de favoritos.
  final Widget? favoriteButton;

  static const double padding = 8;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canOrder = product.canOrder;
    // Agotado: solo la foto se atenúa; los textos conservan su contraste.
    final mutedText = canOrder ? null : context.colors.textSecondary;
    final price = formatMoney(product.precio);
    final image = ProductImage(
      imagenCodigo: product.imagenCodigo,
      imageUrl: product.imageUrl,
      size: imageSize,
      semanticLabel: product.nombre,
    );
    final photo = canOrder ? image : Opacity(opacity: 0.45, child: image);
    final header = favoriteButton == null
        ? photo
        : Stack(
            children: [
              photo,
              Positioned(top: 0, right: 0, child: favoriteButton!),
            ],
          );
    return Card(
      key: Key('product_grid_card_${product.id}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: 8),
            // Se anuncia en una sola frase: «Nombre, precio, estado».
            Semantics(
              container: true,
              label:
                  '${product.nombre}, $price, '
                  '${StockBadge.labelOf(context, product)}',
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: mutedText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      price,
                      style: textTheme.titleMedium?.copyWith(
                        color: mutedText ?? context.colors.highlightText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    StockBadge(product: product),
                  ],
                ),
              ),
            ),
            const Spacer(),
            if (action case final action? when canOrder) ...[
              const SizedBox(height: 8),
              // A todo el ancho y sin escalar: conserva los 48 dp táctiles.
              // Con letra de ×1,3 o más el menú ya usa la lista.
              action,
            ],
          ],
        ),
      ),
    );
  }
}
