import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Carrito (RF-13). Por ahora solo el estado vacío.
class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Carrito')),
    body: MessageView(
      icon: Icons.shopping_cart_outlined,
      title: 'Tu carrito está vacío',
      message: 'Agrega productos desde el menú para hacer tu pedido.',
      actionLabel: 'Ver menú',
      onAction: () => context.go(AppRoutes.menu),
    ),
  );
}
