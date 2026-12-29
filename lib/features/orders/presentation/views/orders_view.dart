import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/pickup_code_card.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Mis pedidos (RF-26): en curso arriba y luego los anteriores. Se
/// actualiza solo mientras haya pedidos en curso (RF-27).
class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.navOrders)),
    body: BlocBuilder<OrdersViewModel, OrdersState>(
      builder: (context, state) {
        final viewModel = context.read<OrdersViewModel>();
        return switch (state.status) {
          OrdersStatus.loading => const LoadingView(),
          OrdersStatus.failure => MessageView.error(
            failure: state.error,
            onRetry: viewModel.load,
          ),
          OrdersStatus.ready when state.orders.isEmpty => RefreshIndicator(
            onRefresh: viewModel.load,
            child: RefreshableMessageView(
              child: MessageView(
                icon: Icons.receipt_long_outlined,
                title: context.l10n.ordersEmptyTitle,
                message: context.l10n.ordersEmptyMessage,
                actionLabel: context.l10n.viewMenu,
                onAction: () => context.go(AppRoutes.menu),
              ),
            ),
          ),
          OrdersStatus.ready => RefreshIndicator(
            onRefresh: viewModel.load,
            child: _OrdersList(orders: state.orders),
          ),
        };
      },
    ),
  );
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final active = orders.where((o) => o.isActive).toList();
    final past = orders.where((o) => !o.isActive).toList();
    return ListView(
      key: const Key('orders_list'),
      padding: context.centered(const EdgeInsets.fromLTRB(16, 8, 16, 24)),
      children: [
        if (active.isNotEmpty) ...[
          _Header(
            title: context.l10n.orderInProgress,
            subtitle: context.l10n.orderLiveHint,
          ),
          for (final order in active) _OrderCard(order: order),
        ],
        if (past.isNotEmpty) ...[
          _Header(title: context.l10n.orderHistory),
          for (final order in past) _OrderCard(order: order),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(
              color: context.colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subtitle case final subtitle?)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sync, size: 14, color: context.colors.textMuted),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('order_${order.id}'),
          onTap: () => context.push(AppRoutes.orderDetail(order.id)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      l10n.orderNumber(order.id),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    OrderStatusChip(
                      status: order.estado,
                      modality: order.modalidad,
                      fallbackLabel: order.estadoRaw,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${context.orderDateTime(order.createdAt)} · '
                  '${context.orderModalityLabel(order.modalidad, fallback: order.modalidadRaw)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                if (order.place case final place?)
                  Text(
                    place.label,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                if (order.codigoRetiro case final code?
                    when order.showsPickupCode) ...[
                  const SizedBox(height: 8),
                  PickupCodeLine(code: code, isDelivery: order.isDelivery),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.lines.map((l) => l.nombre).join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatMoney(order.total),
                      style: textTheme.titleMedium?.copyWith(
                        color: context.colors.highlightText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
