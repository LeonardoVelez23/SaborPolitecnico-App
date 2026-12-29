import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/charge_sheet.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/pickup_code_dialog.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_order_card.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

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
        ScaffoldMessenger.of(context).showAppSnackBar(
          content: Text(context.l10n.failure(state.actionFailure!)),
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
                  ? RefreshableMessageView(
                      child: MessageView(icon: emptyIcon, title: emptyTitle),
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
                            onAdvance: (to) => _advance(context, order, to),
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

  /// Avanza [order]; entregar un pedido en línea pide antes el código de
  /// retiro del cliente (RF-98).
  Future<void> _advance(
    BuildContext context,
    StaffOrder order,
    StaffOrderStatus to,
  ) async {
    final viewModel = context.read<StaffOrdersViewModel>();
    if (!StaffRules.requiresPickupCode(order, to)) {
      await viewModel.changeStatus(order, to);
      return;
    }
    final l10n = context.l10n;
    final role = viewModel.actor.role;
    String? errorOf() {
      // El error se muestra en el diálogo, no detrás de él.
      final failure = viewModel.state.actionFailure;
      viewModel.clearActionFailure();
      return failure == null ? l10n.loadError : l10n.failure(failure);
    }

    await showPickupCodeDialog(
      context,
      orderId: order.id,
      blocked: order.codigoBloqueado,
      canBypass: role.canDeliverWithoutCode,
      onSubmit: (code) async {
        final ok = await viewModel.changeStatus(order, to, pickupCode: code);
        if (ok) return const PickupAttempt();
        final failure = viewModel.state.actionFailure;
        final tooMany =
            failure is ServerFailure &&
            (failure.statusCode == 429 ||
                failure.apiCode == 'codigo_bloqueado');
        return PickupAttempt(error: errorOf(), blocked: tooMany);
      },
      onBypass: () async {
        final ok = await viewModel.changeStatus(order, to, withoutCode: true);
        return ok ? null : errorOf();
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
          messenger.showAppSnackBar(content: Text(l10n.staffCharged));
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
