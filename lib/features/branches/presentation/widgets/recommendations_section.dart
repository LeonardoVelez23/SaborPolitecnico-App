import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_distance.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_rating_text.dart';

/// «Recomendados para «texto»» con hasta 3 tarjetas sobre la lista de locales.
class RecommendationsSection extends StatelessWidget {
  const RecommendationsSection({
    required this.query,
    required this.recommendations,
    required this.onChoose,
    super.key,
  });

  final String query;
  final List<BranchRecommendation> recommendations;
  final ValueChanged<Branch> onChoose;

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('recommendations_section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.l10n.recommendationsTitle(query),
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8),
        for (final item in recommendations) ...[
          RecommendationCard(
            recommendation: item,
            onChoose: () => onChoose(item.branch),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// Tarjeta compacta de un local recomendado.
class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    required this.recommendation,
    required this.onChoose,
    super.key,
  });

  final BranchRecommendation recommendation;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final branch = recommendation.branch;
    final km = recommendation.distanceKm;
    final match = recommendation.matches.firstOrNull;
    return Card(
      key: Key('recommendation_${branch.id}'),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    branch.restauranteNombre,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    branch.nombre,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  if (branch.hasRating || km != null) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 2,
                      children: [
                        BranchRatingText(branch: branch),
                        if (km != null)
                          Text(
                            branchDistanceLabel(l10n, km * 1000),
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (match != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      match,
                      key: Key('recommendation_match_${branch.id}'),
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: Key('recommendation_choose_${branch.id}'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: onChoose,
              child: Text(l10n.locationChoose),
            ),
          ],
        ),
      ),
    );
  }
}
