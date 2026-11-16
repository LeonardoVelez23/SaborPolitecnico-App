import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/quantity_stepper.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/product_image.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Carrito (RF-13) y envío del pedido (RF-14).
class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) => BlocConsumer<CartViewModel, CartState>(
    listenWhen: (a, b) =>
        b.status == CartStatus.placed && a.placedOrder != b.placedOrder,
    listener: (context, state) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.cartOrderPlaced(state.placedOrder!.id)),
        ),
      );
      context.go(AppRoutes.orders);
    },
    builder: (context, state) => Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navCart),
        actions: [
          if (!state.cart.isEmpty)
            IconButton(
              key: const Key('cart_clear'),
              tooltip: context.l10n.cartClear,
              onPressed: state.isSubmitting
                  ? null
                  : () => _confirmClear(context),
              icon: const Icon(Icons.remove_shopping_cart_outlined),
            ),
        ],
      ),
      body: state.cart.isEmpty && state.loading
          ? const LoadingView()
          : state.cart.isEmpty
          ? MessageView(
              icon: Icons.shopping_cart_outlined,
              title: context.l10n.cartEmptyTitle,
              message: context.l10n.cartEmptyMessage,
              actionLabel: context.l10n.viewMenu,
              onAction: () => context.go(AppRoutes.menu),
            )
          : _CartContent(state: state),
    ),
  );

  Future<void> _confirmClear(BuildContext context) async {
    final viewModel = context.read<CartViewModel>();
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cartClear),
        content: Text(l10n.cartClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('cart_clear_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.cartClear),
          ),
        ],
      ),
    );
    if (confirmed ?? false) viewModel.clear();
  }
}

class _CartContent extends StatelessWidget {
  const _CartContent({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final viewModel = context.read<CartViewModel>();
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            key: const Key('cart_items'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            itemCount: state.cart.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _CartItemTile(
              item: state.cart.items[i],
              busy: state.isSubmitting,
            ),
          ),
        ),
        Material(
          elevation: 8,
          color: context.colors.bgSecondary,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.error case final failure?) ...[
                    ErrorBanner(message: l10n.failure(failure)),
                    const SizedBox(height: 12),
                  ],
                  Text(l10n.cartModeTitle, style: textTheme.labelLarge),
                  const SizedBox(height: 8),
                  SegmentedButton<OrderMode>(
                    key: const Key('cart_mode'),
                    segments: [
                      ButtonSegment(
                        value: OrderMode.enLinea,
                        icon: const Icon(Icons.shopping_bag_outlined),
                        label: Text(l10n.cartModeOnline),
                      ),
                      ButtonSegment(
                        value: OrderMode.presencial,
                        icon: const Icon(Icons.restaurant_outlined),
                        label: Text(l10n.cartModeInPerson),
                      ),
                    ],
                    selected: {state.mode},
                    onSelectionChanged: state.isSubmitting
                        ? null
                        : (selection) => viewModel.selectMode(selection.first),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(l10n.cartTotal, style: textTheme.titleMedium),
                      const Spacer(),
                      Text(
                        formatMoney(state.cart.total),
                        key: const Key('cart_total'),
                        style: textTheme.titleLarge?.copyWith(
                          color: context.colors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.cartTotalNote,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  BusyButton(
                    key: const Key('cart_place_order'),
                    label: l10n.cartPlaceOrder,
                    busy: state.isSubmitting,
                    onPressed: viewModel.placeOrder,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item, required this.busy});

  final CartItem item;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final viewModel = context.read<CartViewModel>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ProductImage(imagenCodigo: item.product.imagenCodigo, size: 56),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.nombre,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.cantidad} × ${formatMoney(item.product.precio)}'
                    ' = ${formatMoney(item.subtotal)}',
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  if (!item.canIncrease)
                    Text(
                      context.l10n.cartMaxReached(item.maxCantidad),
                      style: textTheme.bodySmall?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            QuantityStepper(
              quantity: item.cantidad,
              onDecrease: busy
                  ? null
                  : () =>
                        viewModel.setQuantity(item.product, item.cantidad - 1),
              onIncrease: busy || !item.canIncrease
                  ? null
                  : () => viewModel.add(item.product),
            ),
          ],
        ),
      ),
    );
  }
}
