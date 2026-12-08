import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_labels.dart';

/// Nota del local, «4,6 ★ (32)», solo si tiene calificaciones. El lector de
/// pantalla oye «4,6 de 5 estrellas, 32 calificaciones».
class BranchRatingText extends StatelessWidget {
  const BranchRatingText({required this.branch, super.key});

  final Branch branch;

  @override
  Widget build(BuildContext context) {
    final average = branch.ratingAverage;
    if (!branch.hasRating || average == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Semantics(
      label: branchRatingSemantics(l10n, average, branch.ratingCount),
      excludeSemantics: true,
      child: Text(
        branchRatingLabel(l10n, average, branch.ratingCount),
        key: Key('branch_rating_${branch.id}'),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: context.colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Tipos de cocina del local como texto pequeño; las claves desconocidas se
/// ocultan y sin ninguna no ocupa espacio.
class BranchCuisineText extends StatelessWidget {
  const BranchCuisineText({required this.branch, super.key});

  final Branch branch;

  @override
  Widget build(BuildContext context) {
    final labels = cuisineTagLabels(context.l10n, branch.cuisineTags);
    if (labels.isEmpty) return const SizedBox.shrink();
    return Text(
      labels.join(' · '),
      key: Key('branch_cuisine_${branch.id}'),
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: context.colors.textSecondary),
    );
  }
}
