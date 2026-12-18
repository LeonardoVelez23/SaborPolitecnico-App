import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/membership_chip.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_labels.dart';

/// Estado activo o suspendido (con el motivo) con ícono y texto.
class RestaurantStateLabel extends StatelessWidget {
  const RestaurantStateLabel({required this.restaurant, super.key});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = Theme.of(context).textTheme.bodyMedium;
    final suspended = restaurant.suspendido;
    final color = suspended ? colors.danger : colors.success;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(
                suspended ? Icons.block : Icons.check_circle_outline,
                size: 18,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                restaurant.suspendidoPorMembresia
                    ? l10n.platformSuspendedByMembership
                    : suspended
                    ? l10n.platformStatusSuspended
                    : l10n.platformStatusActive,
                style: text?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        if (suspended &&
            !restaurant.suspendidoPorMembresia &&
            restaurant.motivo != null)
          Text(
            l10n.platformReason(restaurant.motivo!),
            style: text?.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }
}

/// Tarjeta de la lista: nombre, membresía, vencimiento, sucursales y estado.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    required this.restaurant,
    required this.onTap,
    super.key,
  });

  final Restaurant restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final expiry = restaurant.venceEn;
    return Card(
      key: Key('restaurant_${restaurant.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                restaurant.nombre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              MembershipChip(restaurant: restaurant),
              const SizedBox(height: 8),
              Text(
                expiry == null
                    ? l10n.platformNoExpiry
                    : l10n.platformExpiresOn(context.formatDay(expiry)),
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              Text(
                l10n.platformBranchesCount(restaurant.sucursalesTotal),
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              RestaurantStateLabel(restaurant: restaurant),
            ],
          ),
        ),
      ),
    );
  }
}
