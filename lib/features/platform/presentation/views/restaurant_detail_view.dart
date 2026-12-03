import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/membership_rules.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_state.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/membership_chip.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_labels.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/restaurant_card.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/restaurant_dialogs.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Datos, membresía, sucursales y acciones de un restaurante.
class RestaurantDetailView extends StatelessWidget {
  const RestaurantDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<RestaurantDetailViewModel>();
    return BlocBuilder<RestaurantDetailViewModel, RestaurantDetailState>(
      builder: (context, state) {
        final restaurant = state.restaurant;
        return Scaffold(
          appBar: AppBar(
            title: Text(restaurant?.nombre ?? context.l10n.platformDetailTitle),
            bottom: state.busy
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(4),
                    child: LinearProgressIndicator(),
                  )
                : null,
          ),
          body: switch (state.status) {
            RestaurantDetailStatus.loading => const LoadingView(),
            RestaurantDetailStatus.failure => MessageView.error(
              failure: state.failure,
              onRetry: viewModel.load,
            ),
            RestaurantDetailStatus.ready when restaurant != null =>
              RefreshIndicator(
                onRefresh: viewModel.load,
                child: _Body(state: state, restaurant: restaurant),
              ),
            _ => const LoadingView(),
          },
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.restaurant});

  final RestaurantDetailState state;
  final Restaurant restaurant;

  Future<void> _saved(BuildContext context, Future<bool> action) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = context.l10n.platformSaved;
    if (await action) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _renew(BuildContext context) async {
    final viewModel = context.read<RestaurantDetailViewModel>();
    final months = await showRenewSheet(
      context,
      preview: viewModel.previewRenewal,
    );
    if (months == null || !context.mounted) return;
    await _saved(context, viewModel.renew(months));
  }

  Future<void> _changeExpiry(BuildContext context) async {
    final viewModel = context.read<RestaurantDetailViewModel>();
    final choice = await showExpirySheet(
      context,
      current: restaurant.venceEn,
      today: ecuadorToday(DateTime.now()),
    );
    if (choice == null || !context.mounted) return;
    await _saved(context, viewModel.changeExpiry(choice.date));
  }

  Future<void> _suspend(BuildContext context) async {
    final viewModel = context.read<RestaurantDetailViewModel>();
    final reason = await showSuspendSheet(context);
    if (reason == null || !context.mounted) return;
    await _saved(
      context,
      viewModel.suspend(reason: reason.isEmpty ? null : reason),
    );
  }

  Future<void> _reactivate(BuildContext context) async {
    final viewModel = context.read<RestaurantDetailViewModel>();
    if (!await confirmReactivate(context, restaurant.nombre)) return;
    if (!context.mounted) return;
    await _saved(context, viewModel.reactivate());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final expiry = restaurant.venceEn;
    final busy = state.busy;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: context.centered(const EdgeInsets.all(16)),
      children: [
        if (state.actionFailure case final failure?) ...[
          ErrorBanner(message: l10n.failure(failure)),
          const SizedBox(height: 12),
        ],
        RestaurantStateLabel(restaurant: restaurant),
        const SizedBox(height: 16),
        _Section(
          title: l10n.platformSectionData,
          children: [
            _Field(label: l10n.platformFieldRuc, value: restaurant.ruc),
            _Field(label: l10n.platformFieldPhone, value: restaurant.telefono),
            _Field(label: l10n.platformFieldEmail, value: restaurant.correo),
          ],
        ),
        _Section(
          title: l10n.platformSectionMembership,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: MembershipChip(restaurant: restaurant),
            ),
            const SizedBox(height: 8),
            Text(
              expiry == null
                  ? l10n.platformNoExpiry
                  : l10n.platformExpiresOn(context.formatDay(expiry)),
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  key: const Key('action_renew'),
                  onPressed: busy ? null : () => _renew(context),
                  child: Text(l10n.platformActionRenew),
                ),
                OutlinedButton(
                  key: const Key('action_expiry'),
                  onPressed: busy ? null : () => _changeExpiry(context),
                  child: Text(l10n.platformActionChangeExpiry),
                ),
                if (restaurant.suspendido)
                  FilledButton(
                    key: const Key('action_reactivate'),
                    onPressed: busy ? null : () => _reactivate(context),
                    child: Text(l10n.platformActionReactivate),
                  )
                else
                  OutlinedButton(
                    key: const Key('action_suspend'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.danger,
                      side: BorderSide(color: colors.danger),
                    ),
                    onPressed: busy ? null : () => _suspend(context),
                    child: Text(l10n.platformActionSuspend),
                  ),
              ],
            ),
          ],
        ),
        _Section(
          title: l10n.platformSectionBranches,
          children: [
            if (state.branchesFailed)
              Text(
                l10n.platformBranchesError,
                style: textTheme.bodyMedium?.copyWith(color: colors.danger),
              )
            else if (state.branches.isEmpty)
              Text(
                l10n.platformBranchesEmpty,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              )
            else
              for (final branch in state.branches) _BranchTile(branch: branch),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final text = value;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Wrap(
        spacing: 8,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _BranchTile extends StatelessWidget {
  const _BranchTile({required this.branch});

  final PlatformBranch branch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final color = branch.activa ? colors.success : colors.textSecondary;
    return Padding(
      key: Key('branch_${branch.id}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            branch.nombre,
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (branch.direccion.isNotEmpty)
            Text(
              branch.direccion,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(
                  branch.activa
                      ? Icons.check_circle_outline
                      : Icons.pause_circle_outline,
                  size: 16,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  branch.activa
                      ? l10n.platformBranchActive
                      : l10n.platformBranchInactive,
                  style: textTheme.bodySmall?.copyWith(color: color),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
