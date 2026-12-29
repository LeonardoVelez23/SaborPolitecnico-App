import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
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

/// Tiempo estimado de preparación, «~15 min», solo con el local abierto. El
/// lector de pantalla oye «Tiempo estimado 15 minutos».
class BranchEstimateText extends StatelessWidget {
  const BranchEstimateText({
    required this.branch,
    required this.isOpen,
    super.key,
  });

  final Branch branch;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final minutes = branch.estimatedMinutes;
    if (!isOpen || minutes == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Semantics(
      label: l10n.branchEstimateSemantics(minutes),
      excludeSemantics: true,
      child: Text(
        l10n.branchEstimateLabel(minutes),
        key: Key('branch_estimate_${branch.id}'),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: context.colors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Hay tiempo estimado que mostrar ([isOpen] = el local atiende ahora).
bool showsEstimate(Branch branch, {required bool isOpen}) =>
    isOpen && branch.estimatedMinutes != null;

/// Costo del envío a domicilio («Envío a domicilio: $1.50») cuando la sucursal
/// tiene entregas activas.
class BranchDeliveryText extends StatelessWidget {
  const BranchDeliveryText({required this.branch, super.key});

  final Branch branch;

  @override
  Widget build(BuildContext context) {
    final envio = branch.envio;
    if (envio == null) return const SizedBox.shrink();
    final colors = context.colors;
    return Row(
      key: Key('branch_delivery_${branch.id}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.delivery_dining_outlined,
          size: 16,
          color: colors.textSecondary,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            context.l10n.branchDeliveryCost(formatMoney(envio.costo)),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
