import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_schedule_status.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_distance.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_pause_notice.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_rating_text.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_labels.dart';

/// Tarjeta de un local en la lista de «Locales».
///
/// Contiene toda la información relevante del mapa (restaurante, sucursal,
/// dirección, distancia y tiempo estimado aproximado si hay ubicación, estado
/// con horario útil en texto y acciones) para que los lectores de pantalla no
/// dependan del mapa.
class LocationCard extends StatelessWidget {
  const LocationCard({
    required this.branch,
    required this.focused,
    required this.isNearest,
    required this.onTap,
    required this.onChoose,
    required this.onDirections,
    this.onReviews,
    this.favoriteButton,
    this.distance,
    this.now,
    super.key,
  });

  final Branch branch;
  final bool focused;
  final bool isNearest;
  final double? distance;
  final DateTime? now;
  final VoidCallback onTap;
  final VoidCallback onChoose;
  final VoidCallback onDirections;

  /// Abre las reseñas de Google; `null` si la sucursal no tiene id (RF-88).
  final VoidCallback? onReviews;

  /// Botón opcional para guardar o quitar el local de favoritos.
  final Widget? favoriteButton;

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

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: focused ? colors.accent : colors.border,
          width: focused ? 2 : 1,
        ),
      ),
      child: InkWell(
        key: Key('location_row_${branch.id}'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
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
                  ?favoriteButton,
                ],
              ),
              BranchPauseNotice(branch: branch, now: now),
              const SizedBox(height: 8),
              Text(
                branch.restauranteNombre,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                branch.nombre,
                style: textTheme.titleSmall?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (branch.hasRating) ...[
                const SizedBox(height: 4),
                BranchRatingText(branch: branch),
              ],
              if (branch.cuisineTags.isNotEmpty) ...[
                const SizedBox(height: 2),
                BranchCuisineText(branch: branch),
              ],
              if (showsEstimate(branch, isOpen: scheduleStatus.isOpen)) ...[
                const SizedBox(height: 2),
                BranchEstimateText(branch: branch, isOpen: true),
              ],
              if (branch.hasDelivery) ...[
                const SizedBox(height: 4),
                BranchDeliveryText(branch: branch),
              ],
              const SizedBox(height: 4),
              Text(
                branch.direccion,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              if (distance case final meters?) ...[
                const SizedBox(height: 6),
                Wrap(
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
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    key: Key('location_choose_${branch.id}'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: onChoose,
                    child: Text(l10n.locationChoose),
                  ),
                  OutlinedButton.icon(
                    key: Key('location_directions_${branch.id}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: onDirections,
                    icon: const Icon(Icons.directions_outlined, size: 18),
                    label: Text(l10n.locationDirections),
                  ),
                  if (onReviews != null)
                    OutlinedButton.icon(
                      key: Key('location_reviews_${branch.id}'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: onReviews,
                      icon: const Icon(Icons.star_outline, size: 18),
                      label: Text(l10n.locationReviews),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Insignia de estado abierto/cerrado con horario útil y contraste WCAG AA.
class LocationStatusBadge extends StatelessWidget {
  const LocationStatusBadge({
    required this.open,
    required this.label,
    super.key,
  });

  final bool open;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LocationTagChip(
      label: label,
      background: open ? colors.successMuted : colors.dangerMuted,
      foreground: open ? colors.success : colors.danger,
    );
  }
}

/// Etiqueta compacta reutilizable para badges de locales.
class LocationTagChip extends StatelessWidget {
  const LocationTagChip({
    required this.label,
    required this.background,
    required this.foreground,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
