import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/note_sheet.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/pickup_section.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/quantity_stepper.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/reorder_notice_banner.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/remove_with_undo.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/note_text.dart';
import 'package:sabor_politecnico/shared/widgets/product_image.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Carrito (RF-13) y envío del pedido (RF-14).
class CartView extends StatelessWidget {
  const CartView({
    this.branchNameOf,
    this.pickupInfoOf,
    this.pickPickup = showPickupSheet,
    this.clock,
    this.cardPaymentEnabled = true,
    super.key,
  });

  /// Lo que se sabe de la sucursal del carrito para la hora de retiro
  /// (horario y tiempo estimado); lo arma el router (RF-37).
  final PickupInfo Function(int sucursalId)? pickupInfoOf;

  /// Selector de la hora de retiro (en los tests, uno falso).
  final PickupPicker pickPickup;

  /// Reloj (en los tests, uno fijo).
  final DateTime Function()? clock;

  /// Si es falso (Remote Config, RF-53), la nota remite solo a la caja.
  final bool cardPaymentEnabled;

  /// Nombre "Restaurante · Sucursal" de la sucursal del carrito; lo da el
  /// router, que conoce las sucursales (el carrito no depende de `branches`).
  final String? Function(int sucursalId)? branchNameOf;

  @override
  Widget build(BuildContext context) => BlocConsumer<CartViewModel, CartState>(
    listenWhen: (a, b) =>
        b.status == CartStatus.placed && a.placedOrder != b.placedOrder,
    listener: (context, state) {
      ScaffoldMessenger.of(context).showAppSnackBar(
        content: Text(context.l10n.cartOrderPlaced(state.placedOrder!.id)),
      );
      // Directo al seguimiento del pedido nuevo (la pila queda Mis pedidos →
      // detalle, así "atrás" vuelve a la lista).
      context.go(AppRoutes.orderDetail(state.placedOrder!.id));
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
          : _CartContent(
              cardPaymentEnabled: cardPaymentEnabled,
              state: state,
              pickupInfo: switch (state.cart.sucursalId) {
                final id? => pickupInfoOf?.call(id) ?? const PickupInfo(),
                null => const PickupInfo(),
              },
              pickPickup: pickPickup,
              clock: clock ?? DateTime.now,
              branchName: switch (state.cart.sucursalId) {
                final id? => branchNameOf?.call(id),
                null => null,
              },
            ),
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
  const _CartContent({
    required this.state,
    required this.cardPaymentEnabled,
    required this.pickupInfo,
    required this.pickPickup,
    required this.clock,
    this.branchName,
  });

  final CartState state;
  final PickupInfo pickupInfo;
  final PickupPicker pickPickup;
  final DateTime Function() clock;
  final bool cardPaymentEnabled;

  /// Sucursal donde se hará el pedido; `null` si no se conoce.
  final String? branchName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final viewModel = context.read<CartViewModel>();
    final now = clock();
    Future<void> schedule() async {
      final picked = await pickPickup(
        context,
        now,
        state.pickupAt ?? pickupInfo.suggestedPickup(now),
      );
      if (picked != null) viewModel.selectPickup(picked);
    }

    final items = [
      if (state.reorderNotice case final notice?)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ReorderNoticeBanner(
            notice: notice,
            onDismiss: viewModel.dismissReorderNotice,
          ),
        ),
      if (branchName case final name?)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            key: const Key('cart_branch'),
            children: [
              Icon(
                Icons.storefront_outlined,
                size: 20,
                color: context.colors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.cartBranch(name),
                  style: textTheme.bodyMedium?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      for (final item in state.cart.items)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _CartItemTile(item: item, busy: state.isSubmitting),
        ),
    ];
    final summary = Material(
      elevation: 8,
      color: context.colors.bgSecondary,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: context.centered(const EdgeInsets.fromLTRB(16, 12, 16, 16)),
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
              if (state.mode == OrderMode.enLinea) ...[
                const SizedBox(height: 12),
                PickupSection(
                  pickupAt: state.pickupAt,
                  info: pickupInfo,
                  now: now,
                  enabled: !state.isSubmitting,
                  onAsap: () => viewModel.selectPickup(null),
                  onSchedule: schedule,
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(l10n.cartTotal, style: textTheme.titleMedium),
                  Text(
                    formatMoney(state.cart.total),
                    key: const Key('cart_total'),
                    style: textTheme.titleLarge?.copyWith(
                      color: context.colors.highlightText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                cardPaymentEnabled
                    ? l10n.cartTotalNote
                    : l10n.cartTotalNoteCashOnly,
                style: textTheme.bodySmall?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              BusyButton(
                key: const Key('cart_place_order'),
                label: l10n.cartPlaceOrder,
                busy: state.isSubmitting,
                onPressed: () => viewModel.placeOrder(pickup: pickupInfo),
              ),
            ],
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Pantalla baja (horizontal o letra grande): el resumen no cabe fijo
        // abajo, así que se desplaza junto con los productos.
        // El umbral crece con la letra: a ×2 el resumen ocupa el doble
        // (A11Y-04).
        final textScale = MediaQuery.textScalerOf(
          context,
        ).scale(1).clamp(1.0, 2.0);
        if (constraints.maxHeight < _minHeightForFixedSummary * textScale) {
          return ListView(
            key: const Key('cart_items'),
            children: [
              Padding(
                padding: context.centered(
                  const EdgeInsets.fromLTRB(16, 12, 16, 8),
                ),
                child: Column(children: items),
              ),
              summary,
            ],
          );
        }
        return Column(
          children: [
            Expanded(
              child: ListView(
                key: const Key('cart_items'),
                padding: context.centered(
                  const EdgeInsets.fromLTRB(16, 12, 16, 8),
                ),
                children: items,
              ),
            ),
            summary,
          ],
        );
      },
    );
  }
}

/// Alto mínimo para dejar el total y el botón fijos abajo.
const double _minHeightForFixedSummary = 680;

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item, required this.busy});

  final CartItem item;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final viewModel = context.read<CartViewModel>();
    final colors = context.colors;
    final l10n = context.l10n;
    return Dismissible(
      key: ValueKey('cart_item_${item.product.id}'),
      direction: busy ? DismissDirection.none : DismissDirection.startToEnd,
      background: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.danger,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: colors.onDanger),
              const SizedBox(width: 8),
              Text(
                l10n.cartRemove,
                style: textTheme.labelLarge?.copyWith(
                  color: colors.onDanger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
      onDismissed: (_) =>
          removeWithUndo(context, viewModel, item.product, item.cantidad),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  ProductImage(
                    imagenCodigo: item.product.imagenCodigo,
                    imageUrl: item.product.imageUrl,
                    size: 56,
                    semanticLabel: item.product.nombre,
                  ),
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
                            color: colors.textSecondary,
                          ),
                        ),
                        if (!item.canIncrease)
                          Text(
                            l10n.cartMaxReached(item.maxCantidad),
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        if (item.nota case final nota?) ...[
                          const SizedBox(height: 4),
                          NoteText(note: nota),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              QuantityStepper(
                productName: item.product.nombre,
                quantity: item.cantidad,
                onRemove: busy
                    ? null
                    : () => removeWithUndo(
                        context,
                        viewModel,
                        item.product,
                        item.cantidad,
                      ),
                onDecrease: busy
                    ? null
                    : () => viewModel.setQuantity(
                        item.product,
                        item.cantidad - 1,
                      ),
                onIncrease: busy || !item.canIncrease
                    ? null
                    : () => viewModel.add(item.product),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: Key('cart_note_${item.product.id}'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: busy
                      ? null
                      : () async {
                          final note = await showNoteSheet(
                            context,
                            initial: item.nota,
                          );
                          if (note != null) {
                            viewModel.setNote(item.product.id, note);
                          }
                        },
                  icon: const Icon(Icons.edit_note, size: 20),
                  label: Text(
                    item.hasNote ? l10n.cartNoteEdit : l10n.cartNoteAdd,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
