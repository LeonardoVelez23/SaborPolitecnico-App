import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/constants/app_assets.dart';
import 'package:sabor_politecnico/core/images/remote_image_provider.dart';
import 'package:sabor_politecnico/core/utils/image_url.dart';
import 'package:sabor_politecnico/shared/widgets/remote_image_provider_scope.dart';

/// Foto del producto con orden de respaldo:
/// 1. URL pública del servidor ([imageUrl]) con caché en disco y fundido suave.
/// 2. Asset local por [imagenCodigo] (`assets/images/productos/<codigo>.webp`).
/// 3. Marcador con ícono si no hay foto o ambas fuentes fallan.
class ProductImage extends StatelessWidget {
  const ProductImage({
    this.imagenCodigo,
    this.imageUrl,
    this.semanticLabel,
    this.size = 80,
    this.remoteImageProvider,
    super.key,
  });

  final String? imagenCodigo;
  final String? imageUrl;

  /// Etiqueta accesible (p. ej. el nombre del producto). Si se omite o queda
  /// vacía, la imagen se trata como decorativa.
  final String? semanticLabel;
  final double size;

  /// Proveedor inyectable para red (p. ej. pruebas sin red). Si es `null`,
  /// toma el de [RemoteImageProviderScope].
  final RemoteImageProvider? remoteImageProvider;

  static const Duration _fadeDuration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final url = parseImageUrl(imageUrl);
    final assetPath = AppAssets.producto(imagenCodigo);
    final cacheExtent = size > 0 ? (size * 3).round() : null;

    final content = url != null
        ? _networkImage(context, url, assetPath, cacheExtent)
        : _assetOrPlaceholder(context, assetPath, cacheExtent);

    final box = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox.square(dimension: size, child: content),
    );

    final label = semanticLabel?.trim();
    if (label == null || label.isEmpty) {
      return ExcludeSemantics(child: box);
    }
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: box,
    );
  }

  Widget _networkImage(
    BuildContext context,
    String url,
    String? assetPath,
    int? cacheExtent,
  ) {
    final resolver =
        remoteImageProvider ?? RemoteImageProviderScope.maybeOf(context);
    final imageProvider = resolver != null
        ? resolver.resolve(
            url,
            cacheWidth: cacheExtent,
            cacheHeight: cacheExtent,
          )
        : ResizeImage.resizeIfNeeded(
            cacheExtent,
            cacheExtent,
            NetworkImage(url),
          );

    return Image(
      key: ValueKey('product_image_net_$url'),
      image: imageProvider,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        if (MediaQuery.disableAnimationsOf(context)) {
          return frame != null ? child : _loadingPlaceholder(context);
        }
        return AnimatedSwitcher(
          duration: _fadeDuration,
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (currentChild, previousChildren) => Stack(
            fit: StackFit.expand,
            children: [...previousChildren, ?currentChild],
          ),
          child: frame != null
              ? KeyedSubtree(
                  key: const ValueKey('product_image_loaded'),
                  child: child,
                )
              : _loadingPlaceholder(context),
        );
      },
      errorBuilder: (context, _, _) =>
          _assetOrPlaceholder(context, assetPath, cacheExtent),
    );
  }

  Widget _assetOrPlaceholder(
    BuildContext context,
    String? assetPath,
    int? cacheExtent,
  ) {
    if (assetPath == null) return _placeholder(context);
    return Image.asset(
      assetPath,
      key: ValueKey('product_image_asset_$assetPath'),
      fit: BoxFit.cover,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      cacheWidth: cacheExtent,
      errorBuilder: (context, _, _) => _placeholder(context),
    );
  }

  Widget _loadingPlaceholder(BuildContext context) => ColoredBox(
    key: const ValueKey('product_image_loading'),
    color: context.colors.bgTertiary,
  );

  Widget _placeholder(BuildContext context) => ColoredBox(
    key: const ValueKey('product_image_placeholder'),
    color: context.colors.bgTertiary,
    child: Icon(
      Icons.restaurant_menu,
      color: context.colors.accentLight,
      size: size * 0.4,
    ),
  );
}
