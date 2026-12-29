import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/platform/open_directions.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_state.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_viewmodel.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/widgets/available_delivery_card.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/widgets/my_delivery_card.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/pickup_code_dialog.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Pantalla «Entregas» del repartidor (M14, fase 1): secciones «Mis entregas»
/// y «Disponibles», recarga automática y acciones de tomar, salir y entregar.
class DeliveriesView extends StatelessWidget {
  const DeliveriesView({this.openUrl = defaultExternalLauncher, super.key});

  /// Abre enlaces externos (`geo:`, Google Maps y `tel:`); inyectable en tests.
  final ExternalUriLauncher openUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<DeliveriesViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.deliveriesTitle)),
      body: BlocConsumer<DeliveriesViewModel, DeliveriesState>(
        listenWhen: (a, b) =>
            b.actionFailure != null && a.actionFailure != b.actionFailure,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showAppSnackBar(
            content: Text(context.l10n.failure(state.actionFailure!)),
          );
          viewModel.clearActionFailure();
        },
        builder: (context, state) => switch (state.status) {
          DeliveriesStatus.loading => const LoadingView(),
          DeliveriesStatus.failure => MessageView.error(
            failure: state.failure,
            onRetry: viewModel.load,
          ),
          DeliveriesStatus.ready => RefreshIndicator(
            onRefresh: viewModel.load,
            child: state.isEmpty
                ? _EmptyBoard(offline: state.offline)
                : _DeliveriesBoardList(
                    state: state,
                    onTake: (order) => unawaited(viewModel.take(order.id)),
                    onDirections: (order) =>
                        unawaited(_openDirections(context, order)),
                    onCall: (order) => unawaited(_callCustomer(context, order)),
                    onStartRoute: (order) =>
                        unawaited(_confirmStartRoute(context, order)),
                    onComplete: (order) =>
                        unawaited(_completeDelivery(context, order)),
                  ),
          ),
        },
      ),
    );
  }

  Future<void> _openDirections(
    BuildContext context,
    DeliveryOrder order,
  ) async {
    final address = order.direccion;
    if (address == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final errorText = context.l10n.deliveryDirectionsError;
    final label = address.alias.isNotEmpty
        ? address.alias
        : context.l10n.staffOrderNumber(order.id);
    final query = [
      if (address.calle.isNotEmpty) address.calle,
      ?address.referencia,
    ].join(', ');
    final opened = await openDirections(
      label: label,
      query: query.isNotEmpty ? query : label,
      latitude: address.latitud,
      longitude: address.longitud,
      launch: openUrl,
    );
    if (!opened) {
      messenger.showAppSnackBar(content: Text(errorText));
    }
  }

  Future<void> _callCustomer(BuildContext context, DeliveryOrder order) async {
    final phone = order.cliente?.telefono;
    if (phone == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final errorText = context.l10n.deliveryCallError;
    final opened = await openPhoneCall(phone, launch: openUrl);
    if (!opened) {
      messenger.showAppSnackBar(content: Text(errorText));
    }
  }

  Future<void> _confirmStartRoute(
    BuildContext context,
    DeliveryOrder order,
  ) async {
    final viewModel = context.read<DeliveriesViewModel>();
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deliveryStartConfirmTitle(order.id)),
        content: Text(l10n.deliveryStartConfirmMessage),
        actions: [
          TextButton(
            key: const Key('delivery_start_cancel'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('delivery_start_confirm'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deliveryStartConfirmAccept),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await viewModel.markOnTheWay(order.id);
    }
  }

  Future<void> _completeDelivery(
    BuildContext context,
    DeliveryOrder order,
  ) async {
    final viewModel = context.read<DeliveriesViewModel>();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final delivered = await showPickupCodeDialog(
      context,
      orderId: order.id,
      blocked: order.codigoBloqueado,
      canBypass: false,
      blockedMessage: l10n.deliveryCodeBlocked,
      requireCashConfirmation: order.requiresCashCollection,
      cashConfirmationLabel: l10n.deliveryCashCheckbox(
        formatMoney(order.total),
      ),
      onSubmitWithCash: (code, {required cashCollected}) async {
        final attempt = await viewModel.complete(
          order,
          pickupCode: code,
          cashCollected: cashCollected,
        );
        return switch (attempt.outcome) {
          DeliverOutcome.delivered => const PickupAttempt(),
          DeliverOutcome.blocked => const PickupAttempt(blocked: true),
          DeliverOutcome.alreadyPaid => PickupAttempt(
            error: l10n.deliveryAlreadyPaidNotice,
            cashRequired: false,
          ),
          DeliverOutcome.cashRequired => PickupAttempt(
            error: l10n.deliveryCashRequiredNotice,
            cashRequired: true,
          ),
          DeliverOutcome.busy => const PickupAttempt(error: ''),
          DeliverOutcome.invalidCode ||
          DeliverOutcome.wrongCode ||
          DeliverOutcome.error => PickupAttempt(
            error: attempt.failure == null
                ? l10n.loadError
                : l10n.failure(attempt.failure!),
          ),
        };
      },
    );
    if (delivered ?? false) {
      messenger.showAppSnackBar(content: Text(l10n.deliveryCompleted));
    }
  }
}

class _EmptyBoard extends StatelessWidget {
  const _EmptyBoard({required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final empty = MessageView(
      icon: Icons.delivery_dining_outlined,
      title: l10n.deliveriesEmptyTitle,
      message: l10n.deliveriesEmptyMessage,
    );
    if (!offline) return RefreshableMessageView(child: empty);
    return Column(
      children: [
        Padding(
          padding: context.centered(const EdgeInsets.fromLTRB(16, 12, 16, 0)),
          child: InfoBanner(
            key: const Key('deliveries_offline_banner'),
            message: l10n.deliveriesOfflineBanner,
          ),
        ),
        Expanded(child: RefreshableMessageView(child: empty)),
      ],
    );
  }
}

class _DeliveriesBoardList extends StatelessWidget {
  const _DeliveriesBoardList({
    required this.state,
    required this.onTake,
    required this.onDirections,
    required this.onCall,
    required this.onStartRoute,
    required this.onComplete,
  });

  final DeliveriesState state;
  final ValueChanged<DeliveryOrder> onTake;
  final ValueChanged<DeliveryOrder> onDirections;
  final ValueChanged<DeliveryOrder> onCall;
  final ValueChanged<DeliveryOrder> onStartRoute;
  final ValueChanged<DeliveryOrder> onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = state.updatedAt ?? DateTime.now();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: context.centered(const EdgeInsets.all(16)),
      children: [
        if (state.offline) ...[
          InfoBanner(
            key: const Key('deliveries_offline_banner'),
            message: l10n.deliveriesOfflineBanner,
          ),
          const SizedBox(height: 12),
        ],
        _SectionHeader(
          key: const Key('deliveries_mine_header'),
          title: l10n.deliveriesMineSection,
          count: state.mias.length,
        ),
        const SizedBox(height: 8),
        if (state.mias.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              l10n.deliveriesMineEmpty,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          )
        else
          for (final order in state.mias)
            MyDeliveryCard(
              order: order,
              now: now,
              busy: state.busyIds.contains(order.id),
              onDirections: () => onDirections(order),
              onCall: () => onCall(order),
              onStartRoute: () => onStartRoute(order),
              onComplete: () => onComplete(order),
            ),
        const SizedBox(height: 8),
        _SectionHeader(
          key: const Key('deliveries_available_header'),
          title: l10n.deliveriesAvailableSection,
          count: state.disponibles.length,
        ),
        const SizedBox(height: 8),
        if (state.disponibles.isEmpty)
          Text(
            l10n.deliveriesAvailableEmpty,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          )
        else
          for (final order in state.disponibles)
            AvailableDeliveryCard(
              order: order,
              now: now,
              busy: state.busyIds.contains(order.id),
              onTake: () => onTake(order),
            ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count, super.key});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: textTheme.titleSmall?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: colors.bgTertiary,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: textTheme.labelMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
