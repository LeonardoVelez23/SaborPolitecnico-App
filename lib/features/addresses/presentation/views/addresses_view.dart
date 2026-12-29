import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/features/addresses/domain/address_rules.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_state.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Mis direcciones (`/perfil/direcciones`): lista de direcciones guardadas,
/// creación (hasta 5), edición y borrado con confirmación.
class AddressesView extends StatelessWidget {
  const AddressesView({required this.onAdd, required this.onEdit, super.key});

  final VoidCallback onAdd;
  final ValueChanged<DeliveryAddress> onEdit;

  Future<void> _confirmDelete(
    BuildContext context,
    DeliveryAddress address,
  ) async {
    final l10n = context.l10n;
    final viewModel = context.read<AddressesViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.addressesDeleteConfirmTitle),
        content: Text(l10n.addressesDeleteConfirmMessage(address.alias)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('address_delete_confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.danger,
              foregroundColor: context.colors.onDanger,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.addressesDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final deleted = await viewModel.delete(address.id);
    if (deleted) {
      messenger
        ..hideCurrentSnackBar()
        ..showAppSnackBar(content: Text(l10n.addressesDeleted));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addressesTitle)),
      body: BlocConsumer<AddressesViewModel, AddressesState>(
        listenWhen: (previous, current) =>
            current.actionError != null &&
            previous.actionError != current.actionError,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showAppSnackBar(content: Text(l10n.failure(state.actionError!)));
          context.read<AddressesViewModel>().clearActionError();
        },
        builder: (context, state) {
          final viewModel = context.read<AddressesViewModel>();
          return switch (state.status) {
            AddressesStatus.loading => const LoadingView(),
            AddressesStatus.failure => MessageView.error(
              failure: state.error,
              onRetry: viewModel.load,
            ),
            AddressesStatus.ready when state.addresses.isEmpty =>
              RefreshIndicator(
                onRefresh: viewModel.load,
                child: RefreshableMessageView(
                  child: MessageView(
                    icon: Icons.location_on_outlined,
                    title: l10n.addressesEmptyTitle,
                    message: l10n.addressesEmptyMessage,
                    actionLabel: l10n.addressesAdd,
                    onAction: onAdd,
                  ),
                ),
              ),
            AddressesStatus.ready => RefreshIndicator(
              onRefresh: viewModel.load,
              child: ListView(
                key: const Key('addresses_list'),
                padding: context.centered(
                  const EdgeInsets.fromLTRB(16, 12, 16, 24),
                ),
                children: [
                  if (state.reachedLimit) ...[
                    InfoBanner(
                      key: const Key('addresses_limit_banner'),
                      message: l10n.addressesLimitReached(
                        AddressRules.maxAddresses,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  for (final address in state.addresses)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _AddressCard(
                        address: address,
                        deleting: state.deletingId == address.id,
                        busy: state.deletingId != null,
                        onEdit: () => onEdit(address),
                        onDelete: () => _confirmDelete(context, address),
                      ),
                    ),
                  const SizedBox(height: 4),
                  FilledButton.icon(
                    key: const Key('addresses_add'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    onPressed: state.canAdd ? onAdd : null,
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: Text(l10n.addressesAdd),
                  ),
                ],
              ),
            ),
          };
        },
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.deleting,
    required this.busy,
    required this.onEdit,
    required this.onDelete,
  });

  final DeliveryAddress address;
  final bool deleting;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      key: Key('address_card_${address.id}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.location_on_outlined,
                color: colors.accentLight,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.alias,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    address.calle,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  if (address.referencia case final ref?) ...[
                    const SizedBox(height: 2),
                    Text(
                      ref,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              key: Key('address_edit_${address.id}'),
              tooltip: l10n.addressesEdit,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: busy ? null : onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              key: Key('address_delete_${address.id}'),
              tooltip: l10n.addressesDelete,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: busy ? null : onDelete,
              icon: deleting
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.delete_outline, color: colors.danger),
            ),
          ],
        ),
      ),
    );
  }
}
