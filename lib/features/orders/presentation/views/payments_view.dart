import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/payment_record.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Mis pagos: historial de pagos del cliente (Perfil → Mis pagos).
class PaymentsView extends StatelessWidget {
  const PaymentsView({super.key, this.now});

  /// Fecha para el total del mes (los tests la fijan).
  final DateTime? now;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.paymentsTitle)),
    body: BlocBuilder<PaymentsViewModel, PaymentsState>(
      builder: (context, state) {
        final viewModel = context.read<PaymentsViewModel>();
        return switch (state.status) {
          PaymentsStatus.loading => const LoadingView(),
          PaymentsStatus.failure => MessageView.error(
            failure: state.error,
            onRetry: viewModel.load,
          ),
          PaymentsStatus.ready when state.payments.isEmpty => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              children: [
                const SizedBox(height: 120),
                MessageView(
                  icon: Icons.payments_outlined,
                  title: context.l10n.paymentsEmptyTitle,
                  message: context.l10n.paymentsEmptyMessage,
                ),
              ],
            ),
          ),
          PaymentsStatus.ready => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _MonthTotal(
                  total: state.payments.approvedTotalInMonth(
                    now ?? DateTime.now(),
                  ),
                ),
                const SizedBox(height: 12),
                for (final payment in state.payments)
                  _PaymentTile(payment: payment),
              ],
            ),
          ),
        };
      },
    ),
  );
}

class _MonthTotal extends StatelessWidget {
  const _MonthTotal({required this.total});

  final double total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.accentMuted,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_month_outlined, color: colors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.l10n.paymentsMonthTotal,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          Text(
            formatMoney(total),
            key: const Key('payments_month_total'),
            style: textTheme.titleLarge?.copyWith(
              color: colors.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});

  final PaymentRecord payment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final (fg, bg) = context.paymentStatusColors(payment.estado);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        key: Key('payment_${payment.id}'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => context.go(AppRoutes.orderDetail(payment.orderId)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: bg,
                foregroundColor: fg,
                child: Icon(switch (payment.metodo) {
                  PaymentMethod.tarjeta => Icons.credit_card,
                  PaymentMethod.efectivo => Icons.payments_outlined,
                  PaymentMethod.transferencia => Icons.account_balance_outlined,
                }),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.orderNumber(payment.orderId),
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${context.orderDateTime(payment.fecha)} · '
                      '${context.paymentMethodLabel(payment.metodo)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    if (payment.referencia case final ref?)
                      Text(
                        ref,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMoney(payment.valor),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      context.paymentStatusLabel(payment.estado),
                      style: textTheme.labelSmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
