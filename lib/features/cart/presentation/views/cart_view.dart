import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/delivery_section.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/note_sheet.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/pickup_section.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/quantity_stepper.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/reorder_notice_banner.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/remove_with_undo.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/note_text.dart';
import 'package:sabor_politecnico/shared/widgets/product_image.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Carrito (RF-13) y envío del pedido (RF-14, M14).
class CartView extends StatelessWidget {
  const CartView({
    this.branchNameOf,
    this.pickupInfoOf,
    this.pickPickup = showPickupSheet,
    this.clock,
    this.cardPaymentEnabled = true,
    this.addresses = const [],
    this.addressesLoading = false,
    this.addressesError,
    this.onReloadAddresses,
    this.onAddAddress,
    this.canAddAddress = true,
    super.key,
  });

  /// Lo que se sabe de la sucursal del carrito para la hora de retiro, pausa
  /// y disponibilidad de envío a domicilio; lo arma el router (RF-37).
  final PickupInfo Function(int sucursalId)? pickupInfoOf;

  /// Selector de la hora de retiro (en los tests, uno falso).
  final PickupPicker pickPickup;

  /// Reloj (en los tests, uno fijo).
  final DateTime Function()? clock;

  /// Si es falso (Remote Config, RF-53), la nota remite solo al pago en
  /// efectivo/caja.
  final bool cardPaymentEnabled;

  /// Nombre "Restaurante · Sucursal" de la sucursal del carrito; lo da el
  /// router, que conoce las sucursales (el carrito no depende de `branches`).
  final String? Function(int sucursalId)? branchNameOf;

  /// Direcciones guardadas del cliente (las entrega el router desde
  /// `AddressesViewModel`; `cart` no importa `addresses`).
  final List<DeliveryAddress> addresses;
  final bool addressesLoading;
  final Failure? addressesError;
  final VoidCallback? onReloadAddresses;

  /// Abre el formulario de nueva dirección y devuelve la creada (o `null`).
  final Future<DeliveryAddress?> Function()? onAddAddress;
  final bool canAddAddress;

  @override
  Widget build(BuildContext context) {
    final quoteViewModel = _maybeQuoteViewModel(context);
    return BlocConsumer<CartViewModel, CartState>(
      listenWhen: (a, b) =>
          b.status == CartStatus.placed && a.placedOrder != b.placedOrder,
      listener: (context, state) {
        quoteViewModel?.clear();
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
            : _CartBody(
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
                addresses: addresses,
                addressesLoading: addressesLoading,
                addressesError: addressesError,
                onReloadAddresses: onReloadAddresses,
                onAddAddress: onAddAddress,
                canAddAddress: canAddAddress,
                quoteViewModel: quoteViewModel,
              ),
      ),
    );
  }

  static DeliveryQuoteViewModel? _maybeQuoteViewModel(BuildContext context) {
    try {
      return context.read<DeliveryQuoteViewModel>();
    } on ProviderNotFoundException {
      return null;
    }
  }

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

/// Conecta los cambios de sucursal, subtotal y direcciones con
/// [DeliveryQuoteViewModel] cuando la modalidad elegida es domicilio.
class _CartBody extends StatefulWidget {
  const _CartBody({
    required this.state,
    required this.cardPaymentEnabled,
    required this.pickupInfo,
    required this.pickPickup,
    required this.clock,
    required this.addresses,
    required this.addressesLoading,
    required this.canAddAddress,
    this.addressesError,
    this.onReloadAddresses,
    this.onAddAddress,
    this.branchName,
    this.quoteViewModel,
  });

  final CartState state;
  final PickupInfo pickupInfo;
  final PickupPicker pickPickup;
  final DateTime Function() clock;
  final bool cardPaymentEnabled;
  final String? branchName;
  final List<DeliveryAddress> addresses;
  final bool addressesLoading;
  final Failure? addressesError;
  final VoidCallback? onReloadAddresses;
  final Future<DeliveryAddress?> Function()? onAddAddress;
  final bool canAddAddress;
  final DeliveryQuoteViewModel? quoteViewModel;

  @override
  State<_CartBody> createState() => _CartBodyState();
}

class _CartBodyState extends State<_CartBody> {
  @override
  void initState() {
    super.initState();
    _scheduleSync();
  }

  @override
  void didUpdateWidget(_CartBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.mode != widget.state.mode ||
        oldWidget.state.cart.sucursalId != widget.state.cart.sucursalId ||
        oldWidget.state.cart.total != widget.state.cart.total ||
        oldWidget.pickupInfo.hasDelivery != widget.pickupInfo.hasDelivery ||
        oldWidget.addresses != widget.addresses) {
      _scheduleSync();
    }
    if (_selectedAddress(oldWidget.addresses) case final before?) {
      final after = _selectedAddress(widget.addresses);
      // Misma dirección con otro punto en el mapa: la distancia cambió y la
      // cotización anterior ya no vale, aunque el id sea el mismo.
      if (after != null &&
          (before.latitud != after.latitud ||
              before.longitud != after.longitud)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.quoteViewModel?.retry();
        });
      }
    }
  }

  DeliveryAddress? _selectedAddress(List<DeliveryAddress> addresses) {
    final id = widget.quoteViewModel?.state.addressId;
    return addresses.where((a) => a.id == id).firstOrNull;
  }

  void _scheduleSync() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cartVm = context.read<CartViewModel>();
      if (widget.state.mode == OrderMode.domicilio &&
          !widget.pickupInfo.hasDelivery) {
        cartVm.selectMode(OrderMode.enLinea);
        return;
      }
      final quoteVm = widget.quoteViewModel;
      if (quoteVm == null || widget.state.mode != OrderMode.domicilio) return;
      final currentId = quoteVm.state.addressId;
      final exists =
          currentId != null && widget.addresses.any((a) => a.id == currentId);
      final effectiveAddressId = exists
          ? currentId
          : widget.addresses.firstOrNull?.id;
      quoteVm.sync(
        sucursalId: widget.state.cart.sucursalId,
        addressId: effectiveAddressId,
        subtotal: widget.state.cart.total,
      );
    });
  }

  Future<void> _addAddress() async {
    final created = await widget.onAddAddress?.call();
    if (!mounted || created == null) return;
    widget.quoteViewModel?.selectAddress(
      created.id,
      sucursalId: widget.state.cart.sucursalId,
      subtotal: widget.state.cart.total,
    );
  }

  @override
  Widget build(BuildContext context) {
    final quoteVm = widget.quoteViewModel;
    if (quoteVm == null) {
      return _CartContent(
        state: widget.state,
        cardPaymentEnabled: widget.cardPaymentEnabled,
        pickupInfo: widget.pickupInfo,
        pickPickup: widget.pickPickup,
        clock: widget.clock,
        branchName: widget.branchName,
        addresses: widget.addresses,
        addressesLoading: widget.addressesLoading,
        addressesError: widget.addressesError,
        onReloadAddresses: widget.onReloadAddresses,
        onAddAddress: widget.onAddAddress == null ? null : _addAddress,
        canAddAddress: widget.canAddAddress,
        quoteState: const DeliveryQuoteState(),
        onSelectAddress: (_) {},
        onRetryQuote: () {},
      );
    }
    return BlocBuilder<DeliveryQuoteViewModel, DeliveryQuoteState>(
      bloc: quoteVm,
      builder: (context, quoteState) => _CartContent(
        state: widget.state,
        cardPaymentEnabled: widget.cardPaymentEnabled,
        pickupInfo: widget.pickupInfo,
        pickPickup: widget.pickPickup,
        clock: widget.clock,
        branchName: widget.branchName,
        addresses: widget.addresses,
        addressesLoading: widget.addressesLoading,
        addressesError: widget.addressesError,
        onReloadAddresses: widget.onReloadAddresses,
        onAddAddress: widget.onAddAddress == null ? null : _addAddress,
        canAddAddress: widget.canAddAddress,
        quoteState: quoteState,
        onSelectAddress: (id) => quoteVm.selectAddress(
          id,
          sucursalId: widget.state.cart.sucursalId,
          subtotal: widget.state.cart.total,
        ),
        onRetryQuote: quoteVm.retry,
      ),
    );
  }
}

class _CartContent extends StatelessWidget {
  const _CartContent({
    required this.state,
    required this.cardPaymentEnabled,
    required this.pickupInfo,
    required this.pickPickup,
    required this.clock,
    required this.addresses,
    required this.addressesLoading,
    required this.canAddAddress,
    required this.quoteState,
    required this.onSelectAddress,
    required this.onRetryQuote,
    this.addressesError,
    this.onReloadAddresses,
    this.onAddAddress,
    this.branchName,
  });

  final CartState state;
  final PickupInfo pickupInfo;
  final PickupPicker pickPickup;
  final DateTime Function() clock;
  final bool cardPaymentEnabled;
  final String? branchName;
  final List<DeliveryAddress> addresses;
  final bool addressesLoading;
  final Failure? addressesError;
  final VoidCallback? onReloadAddresses;
  final Future<void> Function()? onAddAddress;
  final bool canAddAddress;
  final DeliveryQuoteState quoteState;
  final ValueChanged<int> onSelectAddress;
  final VoidCallback onRetryQuote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final viewModel = context.read<CartViewModel>();
    final now = clock();
    final effectiveMode =
        state.mode == OrderMode.domicilio && !pickupInfo.hasDelivery
        ? OrderMode.enLinea
        : state.mode;
    final isDelivery = effectiveMode == OrderMode.domicilio;
    final hasValidDeliveryQuote = quoteState.canOrderFor(
      sucursalId: state.cart.sucursalId,
      subtotal: state.cart.total,
    );
    final quote =
        quoteState.isCurrentFor(
          sucursalId: state.cart.sucursalId,
          subtotal: state.cart.total,
        )
        ? quoteState.quote
        : null;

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

    final paymentNote = isDelivery
        ? (cardPaymentEnabled
              ? l10n.cartDeliveryPaymentNote
              : l10n.cartDeliveryPaymentNoteCashOnly)
        : (cardPaymentEnabled
              ? l10n.cartTotalNote
              : l10n.cartTotalNoteCashOnly);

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
              _OrderModeSelector(
                mode: effectiveMode,
                hasDelivery: pickupInfo.hasDelivery,
                enabled: !state.isSubmitting,
                onChanged: viewModel.selectMode,
              ),
              if (effectiveMode == OrderMode.enLinea) ...[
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
              if (isDelivery) ...[
                const SizedBox(height: 12),
                DeliverySection(
                  addresses: addresses,
                  addressesLoading: addressesLoading,
                  addressesError: addressesError,
                  onReloadAddresses: onReloadAddresses,
                  quoteState: quoteState,
                  pickupInfo: pickupInfo,
                  now: now,
                  enabled: !state.isSubmitting,
                  onSelectAddress: onSelectAddress,
                  onRetryQuote: onRetryQuote,
                  onAddAddress: onAddAddress,
                  canAddAddress: canAddAddress,
                ),
              ],
              const SizedBox(height: 16),
              if (isDelivery) ...[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      l10n.cartSubtotal,
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    Text(
                      formatMoney(state.cart.total),
                      key: const Key('cart_subtotal'),
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      l10n.cartDeliveryFee,
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    Text(
                      quote != null && quote.disponible
                          ? formatMoney(quote.costoEnvio)
                          : '—',
                      key: const Key('cart_delivery_cost'),
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(l10n.cartTotal, style: textTheme.titleMedium),
                  Text(
                    formatMoney(
                      isDelivery && quote != null && quote.disponible
                          ? quote.total
                          : state.cart.total,
                    ),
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
                paymentNote,
                key: const Key('cart_payment_note'),
                style: textTheme.bodySmall?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              BusyButton(
                key: const Key('cart_place_order'),
                label: l10n.cartPlaceOrder,
                busy: state.isSubmitting,
                onPressed: isDelivery && !hasValidDeliveryQuote
                    ? null
                    : () => viewModel.placeOrder(
                        pickup: pickupInfo,
                        direccionId: isDelivery ? quoteState.addressId : null,
                        quote: isDelivery ? quote : null,
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    final minHeight = isDelivery
        ? _minHeightForFixedDeliverySummary
        : _minHeightForFixedSummary;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Pantalla baja (horizontal o letra grande): el resumen no cabe fijo
        // abajo, así que se desplaza junto con los productos.
        // El umbral crece con la letra: a ×2 el resumen ocupa el doble
        // (A11Y-04).
        final textScale = MediaQuery.textScalerOf(
          context,
        ).scale(1).clamp(1.0, 2.0);
        if (constraints.maxHeight < minHeight * textScale) {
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

/// Selector adaptable de modalidad: usa `SegmentedButton` cuando cabe sin
/// apretar las etiquetas y baja a chips en `Wrap` con 3 opciones en pantallas
/// angostas o con letra grande (A11Y).
class _OrderModeSelector extends StatelessWidget {
  const _OrderModeSelector({
    required this.mode,
    required this.hasDelivery,
    required this.enabled,
    required this.onChanged,
  });

  final OrderMode mode;
  final bool hasDelivery;
  final bool enabled;
  final ValueChanged<OrderMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = [
      (OrderMode.enLinea, Icons.shopping_bag_outlined, l10n.cartModeOnline),
      (OrderMode.presencial, Icons.restaurant_outlined, l10n.cartModeInPerson),
      if (hasDelivery)
        (
          OrderMode.domicilio,
          Icons.delivery_dining_outlined,
          l10n.cartModeDelivery,
        ),
    ];

    return LayoutBuilder(
      builder: (context, box) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final fitsSegmented =
            !hasDelivery || (box.maxWidth >= 460 && textScale <= 1.2);
        if (fitsSegmented) {
          return SegmentedButton<OrderMode>(
            key: const Key('cart_mode'),
            segments: [
              for (final (value, icon, label) in options)
                ButtonSegment(
                  value: value,
                  icon: Icon(icon),
                  label: Text(label),
                ),
            ],
            selected: {mode},
            onSelectionChanged: enabled
                ? (selection) => onChanged(selection.first)
                : null,
          );
        }
        return Wrap(
          key: const Key('cart_mode'),
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (value, icon, label) in options)
              ChoiceChip(
                key: Key('cart_mode_${value.name}'),
                avatar: Icon(icon, size: 18),
                label: Text(label),
                selected: mode == value,
                onSelected: enabled
                    ? (selected) {
                        if (selected) onChanged(value);
                      }
                    : null,
              ),
          ],
        );
      },
    );
  }
}

/// Alto mínimo para dejar el total y el botón fijos abajo.
const double _minHeightForFixedSummary = 680;

/// En domicilio el resumen incluye dirección y desglose de envío.
const double _minHeightForFixedDeliverySummary = 920;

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
