import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/take_order_product.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Toma de una ronda para la mesa (RF-56): menú de la sucursal con +/− y
/// "Enviar a cocina". Al enviarse llama a [onPlaced].
class TakeOrderView extends StatelessWidget {
  const TakeOrderView({
    required this.tableName,
    required this.onPlaced,
    super.key,
  });

  final String tableName;
  final VoidCallback onPlaced;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<TakeOrderViewModel>();
    final l10n = context.l10n;
    return BlocConsumer<TakeOrderViewModel, TakeOrderState>(
      listenWhen: (a, b) =>
          a.status != b.status &&
          (b.status == TakeOrderStatus.placed ||
              (b.status == TakeOrderStatus.ready && b.failure != null)),
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.status == TakeOrderStatus.placed) {
          messenger.showAppSnackBar(content: Text(l10n.staffRoundSent));
          onPlaced();
        } else if (state.failure case final failure?) {
          messenger.showAppSnackBar(content: Text(l10n.failure(failure)));
        }
      },
      // Con productos cargados, salir pide confirmación: si no, la ronda se
      // perdía sin aviso. Tras enviarla se sale sin preguntar.
      builder: (context, state) => PopScope(
        canPop: state.units == 0 || state.status == TakeOrderStatus.placed,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final navigator = Navigator.of(context);
          if (await _confirmLeave(context)) navigator.pop();
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.staffTakeOrderTitle(tableName))),
          body: switch (state.status) {
            TakeOrderStatus.loading => const LoadingView(),
            TakeOrderStatus.failure => MessageView.error(
              failure: state.failure,
              onRetry: viewModel.load,
            ),
            _ when state.products.isEmpty => MessageView(
              icon: Icons.no_food_outlined,
              title: l10n.staffMenuEmpty,
            ),
            _ => _ProductList(state: state),
          },
          bottomNavigationBar: state.products.isEmpty
              ? null
              : _SendBar(state: state, onSend: viewModel.submit),
        ),
      ),
    );
  }

  Future<bool> _confirmLeave(BuildContext context) async {
    final l10n = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.staffRoundLeaveTitle),
        content: Text(l10n.staffRoundLeaveMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.staffRoundStay),
          ),
          TextButton(
            key: const Key('take_order_leave'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.staffRoundLeave),
          ),
        ],
      ),
    );
    return leave ?? false;
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({required this.state});

  final TakeOrderState state;

  @override
  Widget build(BuildContext context) {
    final byCategory = <String, List<TakeOrderProduct>>{};
    for (final p in state.products) {
      byCategory.putIfAbsent(p.categoria, () => []).add(p);
    }
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: context.centered(const EdgeInsets.fromLTRB(16, 8, 16, 24)),
      children: [
        for (final MapEntry(key: category, value: products)
            in byCategory.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            child: Semantics(
              header: true,
              child: Text(
                category,
                style: textTheme.titleSmall?.copyWith(
                  color: context.colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          for (final product in products)
            _ProductRow(
              product: product,
              quantity: state.quantityOf(product.id),
              enabled: state.status == TakeOrderStatus.ready,
            ),
        ],
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.quantity,
    required this.enabled,
  });

  final TakeOrderProduct product;
  final int quantity;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<TakeOrderViewModel>();
    final l10n = context.l10n;
    final soldOut = product.maxUnits == 0;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(product.nombre),
      subtitle: Text(
        soldOut ? l10n.productSoldOut : formatMoney(product.precio),
        style: soldOut ? TextStyle(color: context.colors.danger) : null,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: Key('take_remove_${product.id}'),
            tooltip: l10n.staffRemoveOne(product.nombre),
            onPressed: enabled && quantity > 0
                ? () => viewModel.remove(product)
                : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 28,
            child: Semantics(
              label: l10n.staffQuantityOf(quantity, product.nombre),
              excludeSemantics: true,
              child: Text(
                '$quantity',
                key: Key('take_qty_${product.id}'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          IconButton(
            key: Key('take_add_${product.id}'),
            tooltip: l10n.staffAddOne(product.nombre),
            onPressed: enabled && quantity < product.maxUnits
                ? () => viewModel.add(product)
                : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

class _SendBar extends StatelessWidget {
  const _SendBar({required this.state, required this.onSend});

  final TakeOrderState state;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final sending = state.status == TakeOrderStatus.submitting;
    return SafeArea(
      child: Padding(
        padding: context.centered(const EdgeInsets.fromLTRB(16, 8, 16, 12)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.staffRoundSummary(
                  state.units,
                  formatMoney(state.total),
                ),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            FilledButton.icon(
              key: const Key('take_submit'),
              onPressed: state.units == 0 || sending ? null : onSend,
              icon: sending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined),
              label: Text(context.l10n.staffSendToKitchen),
            ),
          ],
        ),
      ),
    );
  }
}
