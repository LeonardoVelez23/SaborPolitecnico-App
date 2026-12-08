import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_pause_bar.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Productos de la sucursal (RF-99): un interruptor «Disponible» por producto
/// para agotarlo en un toque, buscador y el botón «Pausar pedidos» (RF-100).
/// Exige un `StaffProductsViewModel` y un `BranchPauseViewModel` arriba.
class StaffProductsView extends StatelessWidget {
  const StaffProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<StaffProductsViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.staffProductsTitle)),
      body: BlocConsumer<StaffProductsViewModel, StaffProductsState>(
        listenWhen: (a, b) =>
            b.actionFailure != null && a.actionFailure != b.actionFailure,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showAppSnackBar(
            content: Text(context.l10n.failure(state.actionFailure!)),
          );
          viewModel.clearActionFailure();
        },
        builder: (context, state) => switch (state.status) {
          StaffProductsStatus.loading => const LoadingView(),
          StaffProductsStatus.failure => MessageView.error(
            failure: state.failure,
            onRetry: viewModel.load,
          ),
          StaffProductsStatus.ready => _Products(state: state),
        },
      ),
    );
  }
}

class _Products extends StatelessWidget {
  const _Products({required this.state});

  final StaffProductsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<StaffProductsViewModel>();
    final visible = state.visible;
    return RefreshIndicator(
      onRefresh: viewModel.load,
      child: ListView(
        padding: context.centered(const EdgeInsets.fromLTRB(16, 16, 16, 24)),
        children: [
          const StaffPauseBar(showPauseButton: true),
          TextField(
            key: const Key('staff_products_search'),
            onChanged: viewModel.search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: l10n.staffProductsSearch,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.staffProductsHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          if (state.products.isEmpty)
            _Message(
              icon: Icons.restaurant_menu_outlined,
              title: l10n.staffProductsEmpty,
            )
          else if (visible.isEmpty)
            _Message(
              icon: Icons.search_off,
              title: l10n.staffProductsNoMatch(state.query.trim()),
            )
          else
            for (final product in visible)
              _ProductTile(
                product: product,
                busy: state.busyIds.contains(product.id),
              ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        Icon(icon, size: 48, color: context.colors.accentLight),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    ),
  );
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.busy});

  final StaffProduct product;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final details = [
      if (product.categoria.isNotEmpty) product.categoria,
      formatMoney(product.precio),
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: SwitchListTile(
        key: Key('staff_product_${product.id}'),
        value: product.disponible,
        onChanged: busy
            ? null
            : (value) => context.read<StaffProductsViewModel>().setAvailable(
                product,
                available: value,
              ),
        title: Text(
          product.nombre,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(details),
            Text(
              product.disponible
                  ? l10n.staffProductAvailable
                  : l10n.staffProductUnavailable,
              key: Key('staff_product_state_${product.id}'),
              style: textTheme.labelMedium?.copyWith(
                color: product.disponible ? colors.success : colors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
