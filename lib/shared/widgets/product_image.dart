import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/constants/app_assets.dart';

/// Foto del producto desde los assets, o un ícono si no hay archivo.
class ProductImage extends StatelessWidget {
  const ProductImage({required this.imagenCodigo, this.size = 80, super.key});

  final String? imagenCodigo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final path = AppAssets.producto(imagenCodigo);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox.square(
        dimension: size,
        child: path == null
            ? _placeholder(context)
            : Image.asset(
                path,
                fit: BoxFit.cover,
                // Decorativa: el nombre del producto ya está al lado (UX-30).
                excludeFromSemantics: true,
                cacheWidth: (size * 3).round(),
                errorBuilder: (_, _, _) => _placeholder(context),
              ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) => ColoredBox(
    color: context.colors.bgTertiary,
    child: Icon(
      Icons.restaurant_menu,
      color: context.colors.accentLight,
      size: size * 0.4,
    ),
  );
}
