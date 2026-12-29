import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_schedule_status.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_distance.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_pause_notice.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_rating_text.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_card.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_labels.dart';

/// Tarjeta flotante sobre el mapa al tocar un marcador o una fila de la lista.
///
/// Muestra restaurante, sucursal, estado con horario útil, distancia y tiempo
/// estimado aproximado, además de los botones «Elegir», «Cómo llegar» y un
/// botón de cerrar accesible de 48 dp.
class LocationFloatingCard extends StatelessWidget {
  const LocationFloatingCard({
    required this.branch,
    required this.isNearest,
    required this.onChoose,
    required this.onDirections,
    this.onReviews,
    this.favoriteButton,
    required this.onClose,
    this.distance,
    this.now,
    super.key,
  });

  final Branch branch;
  final bool isNearest;
  final double? distance;
  final DateTime? now;
  final VoidCallback onChoose;
  final VoidCallback onDirections;

  /// Abre las reseñas de Google; `null` si la sucursal no tiene id (RF-88).
  final VoidCallback? onReviews;

  /// Botón opcional para guardar o quitar el local de favoritos.
  final Widget? favoriteButton;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final scheduleStatus = branchScheduleStatus(branch, now: now);
    final scheduleText = branchScheduleLabel(l10n, scheduleStatus);
    final etaParts = distance == null
        ? const <String>[]
        : travelTimeParts(l10n, distance!);

    return Semantics(
      container: true,
      child: Material(
        key: const Key('location_floating_card'),
        color: colors.bgSecondary,
        elevation: 6,
        shadowColor: colors.textPrimary.withValues(alpha: 0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: colors.borderStrong),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            branch.restauranteNombre,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            branch.nombre,
                            style: textTheme.titleSmall?.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ?favoriteButton,
                  IconButton(
                    key: const Key('location_floating_card_close'),
                    onPressed: onClose,
                    tooltip: l10n.locationCardClose,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Icon(Icons.close, color: colors.textPrimary),
                  ),
                ],
              ),
              if (branch.hasRating ||
                  branch.cuisineTags.isNotEmpty ||
                  showsEstimate(branch, isOpen: scheduleStatus.isOpen))
                Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 2),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      BranchRatingText(branch: branch),
                      BranchCuisineText(branch: branch),
                      BranchEstimateText(
                        branch: branch,
                        isOpen: scheduleStatus.isOpen,
                      ),
                    ],
                  ),
                ),
              if (branch.hasDelivery)
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 4),
                  child: BranchDeliveryText(branch: branch),
                ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    LocationStatusBadge(
                      open: scheduleStatus.isOpen,
                      label: scheduleText,
                    ),
                    if (isNearest)
                      LocationTagChip(
                        label: l10n.locationNearest,
                        background: colors.accentMuted,
                        foreground: colors.accent,
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: BranchPauseNotice(branch: branch, now: now),
              ),
              if (distance case final meters?) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        branchDistanceLabel(l10n, meters),
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      for (final eta in etaParts)
                        Text(
                          eta,
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      key: Key('location_floating_choose_${branch.id}'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: onChoose,
                      child: Text(l10n.locationChoose),
                    ),
                    OutlinedButton.icon(
                      key: Key('location_floating_directions_${branch.id}'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: onDirections,
                      icon: const Icon(Icons.directions_outlined, size: 18),
                      label: Text(l10n.locationDirections),
                    ),
                    if (onReviews != null)
                      OutlinedButton.icon(
                        key: Key('location_floating_reviews_${branch.id}'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: onReviews,
                        icon: const Icon(Icons.star_outline, size: 18),
                        label: Text(l10n.locationReviews),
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
