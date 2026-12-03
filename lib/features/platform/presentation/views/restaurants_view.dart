import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/platform/domain/membership_rules.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_state.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_labels.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/restaurant_card.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Restaurantes y membresías de la plataforma (solo superadmin).
class RestaurantsView extends StatelessWidget {
  const RestaurantsView({
    required this.onOpen,
    required this.onCreate,
    super.key,
  });

  final ValueChanged<int> onOpen;

  /// Abre el formulario de restaurante nuevo.
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<RestaurantsViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.platformTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new_restaurant'),
        onPressed: onCreate,
        icon: const Icon(Icons.add),
        label: Text(context.l10n.platformNewRestaurant),
      ),
      body: BlocBuilder<RestaurantsViewModel, RestaurantsState>(
        builder: (context, state) => switch (state.status) {
          RestaurantsStatus.loading => const LoadingView(),
          RestaurantsStatus.failure => MessageView.error(
            failure: state.failure,
            onRetry: viewModel.load,
          ),
          RestaurantsStatus.ready when state.restaurants.isEmpty =>
            RefreshIndicator(
              onRefresh: viewModel.load,
              child: RefreshableMessageView(
                child: MessageView(
                  icon: Icons.storefront_outlined,
                  title: context.l10n.platformEmptyTitle,
                  message: context.l10n.platformEmptyMessage,
                ),
              ),
            ),
          RestaurantsStatus.ready => RefreshIndicator(
            onRefresh: viewModel.load,
            child: _RestaurantList(state: state, onOpen: onOpen),
          ),
        },
      ),
    );
  }
}

class _RestaurantList extends StatefulWidget {
  const _RestaurantList({required this.state, required this.onOpen});

  final RestaurantsState state;
  final ValueChanged<int> onOpen;

  @override
  State<_RestaurantList> createState() => _RestaurantListState();
}

class _RestaurantListState extends State<_RestaurantList> {
  late final TextEditingController _search = TextEditingController(
    text: widget.state.query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<RestaurantsViewModel>();
    final state = widget.state;
    final summary = state.summary;
    final visible = state.visible;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: context.centered(const EdgeInsets.fromLTRB(16, 16, 16, 88)),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SummaryTile(
              key: const Key('summary_vencidas'),
              count: summary.vencidas,
              label: l10n.platformSummaryOverdue,
              color: context.colors.danger,
              selected: state.filter == RestaurantFilter.vencidas,
              onTap: () => viewModel.toggleFilter(RestaurantFilter.vencidas),
            ),
            _SummaryTile(
              key: const Key('summary_por_vencer'),
              count: summary.porVencer,
              label: l10n.platformSummaryDueSoon,
              color: context.colors.warning,
              selected: state.filter == RestaurantFilter.porVencer,
              onTap: () => viewModel.toggleFilter(RestaurantFilter.porVencer),
            ),
            _SummaryTile(
              key: const Key('summary_suspendidos'),
              count: summary.suspendidos,
              label: l10n.platformSummarySuspended,
              color: context.colors.textSecondary,
              selected: state.filter == RestaurantFilter.suspendidos,
              onTap: () => viewModel.toggleFilter(RestaurantFilter.suspendidos),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('restaurant_search'),
          controller: _search,
          onChanged: viewModel.setQuery,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.platformSearchHint,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final filter in RestaurantFilter.values)
              ChoiceChip(
                key: Key('filter_${filter.name}'),
                label: Text(context.filterLabel(filter)),
                selected: state.filter == filter,
                onSelected: (_) => viewModel.setFilter(filter),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                const Icon(Icons.search_off, size: 48),
                const SizedBox(height: 12),
                Text(
                  l10n.platformNoResultsTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.platformNoResultsMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  key: const Key('clear_filters'),
                  onPressed: () {
                    _search.clear();
                    viewModel
                      ..setQuery('')
                      ..setFilter(RestaurantFilter.all);
                  },
                  child: Text(l10n.platformClearFilters),
                ),
              ],
            ),
          )
        else
          for (final restaurant in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RestaurantCard(
                restaurant: restaurant,
                onTap: () => widget.onOpen(restaurant.id),
              ),
            ),
      ],
    );
  }
}

/// Resumen que también filtra al tocarlo.
class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.count,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final int count;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '$count $label',
      excludeSemantics: true,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 104, minHeight: 56),
        child: Material(
          color: selected
              ? context.colors.accentMuted
              : context.colors.bgSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: selected ? context.colors.accent : context.colors.border,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count',
                    style: textTheme.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(label, style: textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
