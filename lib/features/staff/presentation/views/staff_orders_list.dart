import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/charge_sheet.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_order_card.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Lista de pedidos del personal con sus estados de carga, vacío y error.
/// [select] elige qué pedidos muestra (cola de cocina, listos, mesa...).
class StaffOrdersList extends StatelessWidget {
  const StaffOrdersList({
    required this.select,
    required this.emptyIcon,
    required this.emptyTitle,
    this.bottomPadding = 16,
    super.key,
  });

  final List<StaffOrder> Function(StaffOrdersState state) select;
  final IconData emptyIcon;
  final String emptyTitle;

  /// Espacio al final (p. ej. para no tapar con un botón flotante).
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<StaffOrdersViewModel>();
    return BlocConsumer<StaffOrdersViewModel, StaffOrdersState>(
      listenWhen: (a, b) =>
          b.actionFailure != null && a.actionFailure != b.actionFailure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.failure(state.actionFailure!))),
        );
        viewModel.clearActionFailure();
      },
      builder: (context, state) {
        switch (state.status) {
          case StaffOrdersStatus.loading:
            return const LoadingView();
          case StaffOrdersStatus.failure:
            return MessageView.error(
              failure: state.failure,
              onRetry: viewModel.load,
            );
          case StaffOrdersStatus.ready:
            final orders = select(state);
            return RefreshIndicator(
              onRefresh: viewModel.load,
              child: orders.isEmpty
                  ? ListView(
                      children: [
                        const SizedBox(height: 80),
                        MessageView(icon: emptyIcon, title: emptyTitle),
                      ],
                    )
                  : ListView(
                      padding: context.centered(
                        EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
                      ),
                      children: [
                        for (final order in orders)
                          StaffOrderCard(
                            order: order,
                            role: viewModel.actor.role,
                            now: state.updatedAt ?? DateTime.now(),
                            busy: state.busyIds.contains(order.id),
                            paymentsKnown: state.paymentsKnown,
                            onAdvance: (to) =>
                                viewModel.changeStatus(order, to),
                            onCharge: () => _charge(context, order),
                            onCancel: () => _cancel(context, order),
                          ),
                      ],
                    ),
            );
        }
      },
    );
  }

  Future<void> _charge(BuildContext context, StaffOrder order) {
    final viewModel = context.read<StaffOrdersViewModel>();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    return showChargeSheet(
      context,
      order: order,
      onCharge: (method, reference) async {
        final ok = await viewModel.charge(
          order,
          method: method,
          reference: reference,
        );
        if (ok) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.staffCharged)));
          return null;
        }
        // El error se muestra en la hoja, no detrás de ella.
        final failure = viewModel.state.actionFailure;
        viewModel.clearActionFailure();
        return failure == null ? l10n.loadError : l10n.failure(failure);
      },
    );
  }

  Future<void> _cancel(BuildContext context, StaffOrder order) async {
    final viewModel = context.read<StaffOrdersViewModel>();
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.staffCancelTitle(order.id)),
        content: Text(l10n.staffCancelMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.staffCancelKeep),
          ),
          FilledButton(
            key: const Key('cancel_confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.staffCancelConfirm),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await viewModel.changeStatus(order, StaffOrderStatus.cancelado);
    }
  }
}
