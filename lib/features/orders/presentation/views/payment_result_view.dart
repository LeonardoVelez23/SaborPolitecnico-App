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
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Resultado del pago de un pedido (RF-22): se abre al volver de Payphone
/// y muestra el monto, la referencia y el estado que registró el servidor.
/// La app nunca decide si el pago se aprobó: consulta Mis pedidos.
class PaymentResultView extends StatefulWidget {
  const PaymentResultView({required this.orderId, super.key});

  final int orderId;

  @override
  State<PaymentResultView> createState() => _PaymentResultViewState();
}

class _PaymentResultViewState extends State<PaymentResultView> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    context.read<OrdersViewModel>().load().whenComplete(() {
      if (mounted) setState(() => _checking = false);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.paymentResultTitle)),
    body: BlocBuilder<OrdersViewModel, OrdersState>(
      builder: (context, state) {
        final l10n = context.l10n;
        final order = state.byId(widget.orderId);
        final payment = order?.payment;
        if (payment != null) {
          return _Result(orderId: widget.orderId, payment: payment);
        }
        if (_checking || state.status == OrdersStatus.loading) {
          return _Checking(message: l10n.paymentResultChecking);
        }
        if (order == null) {
          return MessageView(icon: Icons.search_off, title: l10n.orderNotFound);
        }
        return MessageView(
          key: const Key('payment_result_none'),
          icon: Icons.credit_card_off_outlined,
          title: l10n.paymentResultNone,
          message: l10n.paymentResultNoneMessage,
          actionLabel: l10n.paymentResultViewOrder,
          onAction: () => context.go(AppRoutes.orderDetail(widget.orderId)),
        );
      },
    ),
  );
}

class _Checking extends StatelessWidget {
  const _Checking({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(message),
      ],
    ),
  );
}

class _Result extends StatelessWidget {
  const _Result({required this.orderId, required this.payment});

  final int orderId;
  final Payment payment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final (foreground, background) = context.paymentStatusColors(
      payment.estado,
    );
    final (icon, title) = switch (payment.estado) {
      PaymentStatus.aprobado => (
        Icons.check_rounded,
        l10n.paymentResultApproved,
      ),
      PaymentStatus.pendiente => (
        Icons.hourglass_top_rounded,
        l10n.paymentResultPending,
      ),
      PaymentStatus.rechazado => (
        Icons.close_rounded,
        l10n.paymentResultRejected,
      ),
      PaymentStatus.reembolsado => (
        Icons.undo_rounded,
        l10n.paymentResultRefunded,
      ),
    };
    final labelStyle = textTheme.bodyMedium?.copyWith(
      color: colors.textSecondary,
    );
    final valueStyle = textTheme.bodyMedium?.copyWith(
      color: colors.textPrimary,
      fontWeight: FontWeight.w600,
    );

    Widget row(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: labelStyle),
          const SizedBox(width: 16),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: value),
          ),
        ],
      ),
    );

    return ListView(
      padding: context.centered(
        const EdgeInsets.fromLTRB(16, 32, 16, 32),
        maxWidth: ContentWidth.form,
      ),
      children: [
        Center(
          child: CircleAvatar(
            radius: 36,
            backgroundColor: background,
            child: Icon(icon, size: 40, color: foreground),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          key: const Key('payment_result_title'),
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          formatMoney(payment.valor),
          key: const Key('payment_result_amount'),
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            color: colors.highlightText,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                row(
                  l10n.paymentAmount,
                  Text(formatMoney(payment.valor), style: valueStyle),
                ),
                const Divider(height: 1),
                row(
                  l10n.paymentReference,
                  Text(
                    payment.referencia ?? l10n.paymentNoReference,
                    key: const Key('payment_result_reference'),
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
                const Divider(height: 1),
                row(
                  l10n.paymentStatus,
                  PaymentStatusChip(status: payment.estado),
                ),
                const Divider(height: 1),
                row(
                  l10n.paymentMethod,
                  Text(
                    context.paymentMethodLabel(payment.metodo),
                    style: valueStyle,
                  ),
                ),
                if (payment.fecha case final fecha?) ...[
                  const Divider(height: 1),
                  row(
                    l10n.paymentDate,
                    Text(context.orderDateTime(fecha), style: valueStyle),
                  ),
                ],
                const Divider(height: 1),
                row(
                  l10n.paymentOrder,
                  Text(l10n.orderNumber(orderId), style: valueStyle),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('payment_result_view_order'),
          onPressed: () => context.go(AppRoutes.orderDetail(orderId)),
          child: Text(l10n.paymentResultViewOrder),
        ),
      ],
    );
  }
}
