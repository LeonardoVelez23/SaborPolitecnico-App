import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/order_rating_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/order_rating_card.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/payment_page.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/pickup_code_card.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/clock_time.dart';
import 'package:sabor_politecnico/shared/widgets/note_text.dart';
import 'package:sabor_politecnico/shared/widgets/pickup_label.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/product_image.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Detalle de un pedido (RF-28): avance del estado, productos, total y
/// pago. Usa los datos de Mis pedidos, así que también se actualiza solo.
class OrderDetailView extends StatelessWidget {
  const OrderDetailView({
    required this.orderId,
    this.openPage = openPaymentPage,
    this.cardPaymentEnabled = true,
    this.reviewUriOf,
    this.openLink,
    this.createRatingViewModel,
    this.onReorder,
    this.clock,
    super.key,
  });

  final int orderId;

  /// «Pedir de nuevo»: arma el carrito con los productos del pedido. Devuelve
  /// `Success(true)` si quedó listo, `Success(false)` si el cliente canceló y
  /// `Failed` si no se pudo. Lo arma `app/router`: `orders` no conoce `cart`
  /// ni `menu`. `null` oculta el botón.
  final Future<Result<bool>> Function(Order order)? onReorder;

  /// Reloj (en los tests, uno fijo).
  final DateTime Function()? clock;

  /// Si es falso (Remote Config, RF-53, CA-52), no se ofrece pagar con
  /// tarjeta y se indica pagar en caja. El backend aplica sus reglas igual.
  final bool cardPaymentEnabled;

  /// Formulario de reseña de Google de la sucursal del pedido, o `null` si no
  /// tiene (RF-88). Lo arma `app/router`: `orders` no conoce `branches`.
  final Uri? Function(int sucursalId)? reviewUriOf;

  /// Abre un enlace fuera de la app.
  final Future<bool> Function(Uri url)? openLink;

  /// Crea el viewmodel para calificar el pedido; `null` oculta la tarjeta de
  /// calificar (la calificación ya hecha sí se muestra).
  final OrderRatingViewModel Function(int orderId)? createRatingViewModel;

  /// Abre la página de pago de Payphone (en los tests, una función falsa).
  final OpenPaymentPage openPage;

  /// Solo pedidos entregados con sucursal que tenga id de Google (RN-76).
  Uri? _reviewUri(Order order) {
    final branchId = order.place?.sucursalId;
    if (order.estado != OrderStatus.entregado || branchId == null) return null;
    return reviewUriOf?.call(branchId);
  }

  void _pay(BuildContext context, int id) =>
      unawaited(_payImpl(context, id, openPage));

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OrdersViewModel, OrdersState>(
        builder: (context, state) {
          final order = state.byId(orderId);
          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.orderNumber(orderId))),
            body: switch ((state.status, order)) {
              (_, final Order order) => _Detail(
                order: order,
                paying: state.payingOrderId == order.id,
                onPay: () => _pay(context, order.id),
                cardPaymentEnabled: cardPaymentEnabled,
                reviewUri: _reviewUri(order),
                openLink: openLink,
                createRatingViewModel: createRatingViewModel,
                onReorder: onReorder,
                now: (clock ?? DateTime.now)(),
                onRated: () =>
                    unawaited(context.read<OrdersViewModel>().load()),
              ),
              (OrdersStatus.loading, _) => const LoadingView(),
              _ => MessageView(
                icon: Icons.search_off,
                title: context.l10n.orderNotFound,
              ),
            },
          );
        },
      );
}

Future<void> _payImpl(
  BuildContext context,
  int orderId,
  OpenPaymentPage openPage,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final viewModel = context.read<OrdersViewModel>();
  final result = await viewModel.startCardPayment(orderId);
  final message = switch (result) {
    Success(:final value) =>
      await openPage(value) ? null : l10n.orderPayOpenError,
    Failed(:final failure) => l10n.failure(failure),
  };
  if (result is Success<Uri> && message == null) {
    viewModel.awaitPaymentReturn(orderId);
  }
  if (message == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showAppSnackBar(content: Text(message));
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.order,
    required this.paying,
    required this.onPay,
    required this.cardPaymentEnabled,
    required this.onRated,
    required this.now,
    this.onReorder,
    this.createRatingViewModel,
    this.reviewUri,
    this.openLink,
  });

  final OrderRatingViewModel Function(int orderId)? createRatingViewModel;
  final VoidCallback onRated;
  final Future<Result<bool>> Function(Order order)? onReorder;
  final DateTime now;

  final Uri? reviewUri;
  final Future<bool> Function(Uri url)? openLink;
  final Order order;
  final bool paying;
  final VoidCallback onPay;
  final bool cardPaymentEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final sectionStyle = textTheme.titleSmall?.copyWith(
      color: context.colors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    return ListView(
      padding: context.centered(const EdgeInsets.fromLTRB(16, 16, 16, 32)),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${context.orderDateTime(order.createdAt)} · '
                '${context.orderModalityLabel(order.modalidad, fallback: order.modalidadRaw)}',
                style: textTheme.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
            OrderStatusChip(
              status: order.estado,
              modality: order.modalidad,
              fallbackLabel: order.estadoRaw,
            ),
          ],
        ),
        if (order.place case final place?) ...[
          const SizedBox(height: 8),
          _PlaceLine(place: place),
        ],
        if (order.direccionEntrega case final address?) ...[
          const SizedBox(height: 8),
          _DeliveryAddressLine(address: address),
        ],
        if (order.horaRetiro case final pickup? when order.isActive) ...[
          const SizedBox(height: 8),
          _InfoLine(
            key: const Key('order_pickup'),
            icon: Icons.schedule,
            text: context.l10n.orderPickupAt(
              pickupLabel(context, pickup, now, ecuador: true),
            ),
          ),
        ],
        if (order.showsArrivalEstimate) ...[
          const SizedBox(height: 8),
          _InfoLine(
            key: const Key('order_arrival_estimate'),
            icon: Icons.delivery_dining_outlined,
            text: context.l10n.orderArrivalEstimate(
              clockTime(context, order.llegadaEstimadaEn!),
            ),
          ),
        ],
        if (order.showsReadyEstimate) ...[
          const SizedBox(height: 8),
          _InfoLine(
            key: const Key('order_ready_estimate'),
            icon: Icons.timer_outlined,
            text: context.l10n.orderReadyEstimate(
              clockTime(context, order.listoEstimadoEn!),
            ),
          ),
        ],
        if (order.codigoRetiro case final code? when order.showsPickupCode) ...[
          const SizedBox(height: 16),
          PickupCodeCard(code: code, isDelivery: order.isDelivery),
        ],
        const SizedBox(height: 16),
        if (order.estado == OrderStatus.cancelado)
          InfoBanner(message: l10n.orderCancelledInfo)
        else if (order.estado != OrderStatus.desconocido)
          _StatusSteps(current: order.estado, modality: order.modalidad),
        if (order.isActive) ...[
          const SizedBox(height: 12),
          Text(
            l10n.orderChangesHint,
            style: textTheme.bodySmall?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ],
        const SizedBox(height: 24),
        Text(l10n.orderProducts, style: sectionStyle),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (final line in order.lines)
                ListTile(
                  leading: ProductImage(
                    imagenCodigo: line.imagenCodigo,
                    imageUrl: line.imageUrl,
                    size: 44,
                    semanticLabel: line.nombre,
                  ),
                  title: Text(line.nombre),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${line.cantidad} × ${formatMoney(line.precioUnitario)}',
                      ),
                      if (line.nota case final nota?) NoteText(note: nota),
                    ],
                  ),
                  trailing: Text(
                    formatMoney(line.subtotal),
                    style: textTheme.titleSmall,
                  ),
                ),
              const Divider(height: 1),
              if (order.isDelivery || order.costoEnvio > 0) ...[
                ListTile(
                  dense: true,
                  title: Text(
                    l10n.cartSubtotal,
                    style: textTheme.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  trailing: Text(
                    formatMoney(order.subtotalProductos),
                    key: const Key('order_subtotal'),
                    style: textTheme.bodyMedium,
                  ),
                ),
                ListTile(
                  dense: true,
                  title: Text(
                    l10n.cartDeliveryFee,
                    style: textTheme.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  trailing: Text(
                    formatMoney(order.costoEnvio),
                    key: const Key('order_delivery_cost'),
                    style: textTheme.bodyMedium,
                  ),
                ),
                const Divider(height: 1),
              ],
              ListTile(
                title: Text(
                  l10n.cartTotal,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: Text(
                  formatMoney(order.total),
                  key: const Key('order_total'),
                  style: textTheme.titleLarge?.copyWith(
                    color: context.colors.highlightText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(l10n.orderPayment, style: sectionStyle),
        const SizedBox(height: 8),
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              switch (order.payment) {
                final Payment payment => ListTile(
                  key: const Key('order_payment'),
                  leading: const Icon(Icons.payments_outlined),
                  // Wrap: con letra grande el monto baja a otra línea en
                  // vez de apretar la etiqueta (UX-18).
                  title: Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      PaymentStatusChip(status: payment.estado),
                      Text(
                        formatMoney(payment.valor),
                        style: textTheme.titleSmall?.copyWith(
                          color: context.colors.highlightText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    [
                      context.paymentMethodLabel(payment.metodo),
                      ?payment.referencia,
                    ].join(' · '),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(AppRoutes.paymentResult(order.id)),
                ),
                null => ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: Text(l10n.orderNoPayment),
                ),
              },
              if (order.canPayByCard && !cardPaymentEnabled)
                Padding(
                  key: const Key('order_pay_cash_only'),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: InfoBanner(
                    message: order.isDelivery
                        ? l10n.orderPayCashDeliveryOnly
                        : l10n.orderPayCashOnly,
                  ),
                ),
              if (order.canPayByCard && cardPaymentEnabled)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        order.isDelivery
                            ? l10n.orderPayCardDeliveryHint
                            : l10n.orderPayCardHint,
                        style: textTheme.bodySmall?.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      BusyButton(
                        key: const Key('order_pay_card'),
                        label: l10n.orderPayCard(formatMoney(order.total)),
                        busy: paying,
                        onPressed: onPay,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (order.canReorder && onReorder != null) ...[
          const SizedBox(height: 24),
          _ReorderButton(order: order, onReorder: onReorder!),
        ],
        if (order.canRate && createRatingViewModel != null ||
            order.calificacion != null) ...[
          const SizedBox(height: 24),
          OrderRatingCard(
            order: order,
            createViewModel: createRatingViewModel,
            onRated: onRated,
          ),
        ],
        if (reviewUri case final url?) ...[
          const SizedBox(height: 24),
          _ReviewInvite(url: url, openLink: openLink),
        ],
      ],
    );
  }
}

/// Una línea con ícono (retiro programado, hora estimada).
class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text, super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: context.colors.textMuted),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: context.colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

/// «Pedir de nuevo»: llena el carrito con los productos del pedido y lleva a
/// él; si falla avisa con «Reintentar».
class _ReorderButton extends StatefulWidget {
  const _ReorderButton({required this.order, required this.onReorder});

  final Order order;
  final Future<Result<bool>> Function(Order order) onReorder;

  @override
  State<_ReorderButton> createState() => _ReorderButtonState();
}

class _ReorderButtonState extends State<_ReorderButton> {
  bool _busy = false;

  Future<void> _reorder() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final router = GoRouter.maybeOf(context);
    final result = await widget.onReorder(widget.order);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Success(value: true):
        router?.go(AppRoutes.cart);
      case Success():
        break;
      case Failed(:final failure):
        messenger.showAppSnackBar(
          content: Text(l10n.failure(failure)),
          action: failure.code == MessageCode.reorderNothing
              ? null
              : SnackBarAction(label: l10n.retry, onPressed: _reorder),
        );
    }
  }

  @override
  Widget build(BuildContext context) => BusyButton(
    key: const Key('order_reorder'),
    label: context.l10n.orderReorder,
    busy: _busy,
    onPressed: _reorder,
  );
}

/// Invitación discreta a reseñar en Google (RF-88). Nunca ofrece nada a
/// cambio (RN-76).
class _ReviewInvite extends StatelessWidget {
  const _ReviewInvite({required this.url, required this.openLink});

  final Uri url;
  final Future<bool> Function(Uri url)? openLink;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.reviewOpenError;
    final opened = await (openLink?.call(url) ?? Future.value(false));
    if (opened) return;
    messenger
      ..hideCurrentSnackBar()
      ..showAppSnackBar(content: Text(message));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      key: const Key('order_review_card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.orderReviewTitle,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.orderReviewBody,
              style: textTheme.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('order_review_action'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => unawaited(_open(context)),
              icon: const Icon(Icons.star_outline, size: 18),
              label: Text(l10n.orderReviewAction),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pasos del pedido según la modalidad (domicilio incluye «En camino»).
class _StatusSteps extends StatelessWidget {
  const _StatusSteps({required this.current, required this.modality});

  final OrderStatus current;
  final OrderModality modality;

  @override
  Widget build(BuildContext context) {
    final steps = OrderStatus.flowFor(modality);
    final reached = steps.indexOf(current);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (final (i, step) in steps.indexed)
              // El lector de pantalla oye el paso y si está hecho, es el
              // actual o falta; el ícono solo lo decía con color y forma.
              MergeSemantics(
                child: Semantics(
                  key: Key('order_step_semantics_${step.name}'),
                  label: i < reached
                      ? context.l10n.orderStepDone(
                          context.orderStatusLabel(step, modality: modality),
                        )
                      : i == reached
                      ? context.l10n.orderStepCurrent(
                          context.orderStatusLabel(step, modality: modality),
                        )
                      : context.l10n.orderStepPending(
                          context.orderStatusLabel(step, modality: modality),
                        ),
                  selected: i == reached ? true : null,
                  excludeSemantics: true,
                  child: ListTile(
                    key: Key('order_step_${step.name}'),
                    dense: true,
                    leading: Icon(
                      i < reached
                          ? Icons.check_circle
                          : i == reached
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: i <= reached
                          ? context.colors.accent
                          : context.colors.border,
                    ),
                    title: Text(
                      context.orderStatusLabel(step, modality: modality),
                      style: textTheme.bodyLarge?.copyWith(
                        color: i <= reached
                            ? context.colors.textPrimary
                            : context.colors.textMuted,
                        fontWeight: i == reached
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Dirección de entrega de un pedido a domicilio.
class _DeliveryAddressLine extends StatelessWidget {
  const _DeliveryAddressLine({required this.address});

  final OrderDeliveryAddress address;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = context.colors;
    return Row(
      key: const Key('order_delivery_address'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            Icons.location_on_outlined,
            size: 18,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (address.alias.isNotEmpty)
                Text(
                  address.alias,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (address.calle.isNotEmpty)
                Text(
                  address.calle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              if (address.referencia case final ref?)
                Text(
                  ref,
                  style: textTheme.bodySmall?.copyWith(color: colors.textMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Restaurante y sucursal del pedido.
class _PlaceLine extends StatelessWidget {
  const _PlaceLine({required this.place});

  final OrderPlace place;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        Icons.storefront_outlined,
        size: 18,
        color: context.colors.textMuted,
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          place.label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.colors.textSecondary),
        ),
      ),
    ],
  );
}
