import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';

/// Botón accesible de corazón (≥ 48 dp) para agregar o quitar un favorito.
///
/// Expone `Semantics` con `button`, `selected` y la etiqueta correspondiente
/// («Agregar a favoritos» / «Quitar de favoritos»), y respeta
/// `MediaQuery.disableAnimationsOf`.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    required this.isFavorite,
    required this.onPressed,
    this.elevated = false,
    super.key,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  /// Agrega un círculo de fondo con borde para mantener el contraste cuando el
  /// corazón se coloca sobre una fotografía.
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final label = isFavorite ? l10n.favoriteRemove : l10n.favoriteAdd;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final icon = Icon(
      isFavorite ? Icons.favorite : Icons.favorite_border,
      key: ValueKey<bool>(isFavorite),
      color: isFavorite ? colors.highlight : colors.textSecondary,
      size: 22,
    );

    final animatedIcon = disableAnimations
        ? icon
        : AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: icon,
          );

    final visual = elevated
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: colors.bgSecondary.withValues(alpha: 0.92),
              shape: BoxShape.circle,
              border: Border.all(color: colors.border),
            ),
            child: Padding(padding: const EdgeInsets.all(6), child: animatedIcon),
          )
        : animatedIcon;

    return Semantics(
      button: true,
      selected: isFavorite,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: IconButton(
        onPressed: onPressed,
        tooltip: label,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        padding: EdgeInsets.zero,
        icon: visual,
      ),
    );
  }
}
