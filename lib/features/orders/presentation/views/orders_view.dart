import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Mis pedidos (RF-26). Por ahora solo el estado vacío.
class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mis pedidos')),
    body: MessageView(
      icon: Icons.receipt_long_outlined,
      title: 'Aún no tienes pedidos',
      message: 'Cuando hagas un pedido podrás seguir aquí su estado.',
      actionLabel: 'Ver menú',
      onAction: () => context.go(AppRoutes.menu),
    ),
  );
}
