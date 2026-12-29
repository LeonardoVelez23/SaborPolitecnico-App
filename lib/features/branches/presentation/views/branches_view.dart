import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_distance.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_rating_text.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Restaurantes y sucursales para elegir dónde pedir (RF-37). Qué pasa al
/// elegir (avisar si el carrito es de otra sucursal, volver al menú) lo
/// decide quien la abre, con [onSelected].
class BranchesView extends StatelessWidget {
  const BranchesView({required this.onSelected, super.key});

  final void Function(Branch branch) onSelected;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.branchesTitle)),
    // Si falla al recargar con la lista ya visible, se avisa (UX-27).
    body: BlocConsumer<BranchViewModel, BranchState>(
      listenWhen: (previous, current) =>
          current.status == BranchStatus.ready &&
          current.error != null &&
          previous.error != current.error,
      listener: (context, state) => ScaffoldMessenger.of(
        context,
      ).showAppSnackBar(content: Text(context.l10n.failure(state.error!))),
      builder: (context, state) {
        final viewModel = context.read<BranchViewModel>();
        return switch (state.status) {
          BranchStatus.loading => const LoadingView(),
          BranchStatus.failure => MessageView.error(
            failure: state.error,
            onRetry: viewModel.load,
          ),
          BranchStatus.ready when state.branches.isEmpty => RefreshIndicator(
            onRefresh: viewModel.load,
            child: RefreshableMessageView(
              child: MessageView(
                icon: Icons.storefront_outlined,
                title: context.l10n.branchesEmptyTitle,
                message: context.l10n.branchesEmptyMessage,
              ),
            ),
          ),
          BranchStatus.ready => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              key: const Key('branches_list'),
              padding: context.centered(
                const EdgeInsets.fromLTRB(16, 8, 16, 24),
              ),
              children: [
                for (final (restaurant, branches) in _byRestaurant(
                  state.branches,
                  state.distances,
                )) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                    child: Text(
                      restaurant,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final branch in branches)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BranchCard(
                        branch: branch,
                        selected: branch.id == state.selected?.id,
                        distance: state.distances[branch.id],
                        onTap: () => onSelected(branch),
                      ),
                    ),
                ],
              ],
            ),
          ),
        };
      },
    ),
  );

  /// Agrupadas por restaurante. Si se conoce la distancia, las más
  /// cercanas primero (y el restaurante con la sucursal más cercana
  /// primero); si no, en el orden en que llegan.
  static List<(String, List<Branch>)> _byRestaurant(
    List<Branch> branches,
    Map<int, double> distances,
  ) {
    double distanceOf(Branch b) => distances[b.id] ?? double.infinity;
    // `sort` de Dart no es estable: se desempata por la posición original.
    final order = {for (final (i, b) in branches.indexed) b.id: i};
    int byDistance(Branch a, Branch b) {
      final cmp = distanceOf(a).compareTo(distanceOf(b));
      return cmp != 0 ? cmp : order[a.id]!.compareTo(order[b.id]!);
    }

    final sorted = distances.isEmpty
        ? branches
        : ([...branches]..sort(byDistance));
    final groups = <int, (String, List<Branch>)>{};
    for (final b in sorted) {
      groups.putIfAbsent(b.restauranteId, () => (b.restauranteNombre, []));
      groups[b.restauranteId]!.$2.add(b);
    }
    return groups.values.toList();
  }
}

class _BranchCard extends StatelessWidget {
  const _BranchCard({
    required this.branch,
    required this.selected,
    required this.onTap,
    this.distance,
  });

  final Branch branch;
  final bool selected;
  final VoidCallback onTap;

  /// Metros desde el teléfono, si se conocen.
  final double? distance;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: selected ? colors.accent : colors.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.storefront_outlined, color: colors.accentLight),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          branch.nombre,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        _OpenChip(open: branch.abierta),
                        if (distance case final meters?)
                          Text(
                            branchDistanceLabel(l10n, meters),
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      branch.direccion,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    if (branch.telefono case final phone?)
                      Text(
                        phone,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    if (branch.hasDelivery) ...[
                      const SizedBox(height: 4),
                      BranchDeliveryText(branch: branch),
                    ],
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.check_circle,
                  color: colors.accent,
                  semanticLabel: l10n.branchSelected,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OpenChip extends StatelessWidget {
  const _OpenChip({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: open ? colors.successMuted : colors.dangerMuted,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        open ? context.l10n.branchOpen : context.l10n.branchClosed,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: open ? colors.success : colors.danger,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
