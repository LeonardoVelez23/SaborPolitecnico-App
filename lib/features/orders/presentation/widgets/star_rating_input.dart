import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';

/// Cinco estrellas tocables (cada una de 48 dp). El lector de pantalla oye
/// «1 estrella»… «5 estrellas» y cuál está seleccionada; la forma (llena o
/// contorno) dice lo mismo sin depender del color.
class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    required this.value,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  static const count = 5;

  final int? value;
  final ValueChanged<int> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= count; star++)
          Semantics(
            key: Key('star_semantics_$star'),
            button: true,
            enabled: enabled,
            selected: value == star,
            label: l10n.ratingStars(star),
            excludeSemantics: true,
            onTap: enabled ? () => onChanged(star) : null,
            child: InkResponse(
              key: Key('star_$star'),
              onTap: enabled ? () => onChanged(star) : null,
              radius: 24,
              child: SizedBox.square(
                dimension: 48,
                child: Icon(
                  value != null && star <= value!
                      ? Icons.star
                      : Icons.star_border,
                  size: 32,
                  color: value != null && star <= value!
                      ? colors.highlightText
                      : colors.borderStrong,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
