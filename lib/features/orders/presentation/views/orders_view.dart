import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Mis pedidos (RF-26). Por ahora solo el estado vacío.
class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.navOrders)),
    body: MessageView(
      icon: Icons.receipt_long_outlined,
      title: context.l10n.ordersEmptyTitle,
      message: context.l10n.ordersEmptyMessage,
      actionLabel: context.l10n.viewMenu,
      onAction: () => context.go(AppRoutes.menu),
    ),
  );
}
