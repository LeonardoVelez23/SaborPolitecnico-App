import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/quantity_stepper.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/remove_with_undo.dart';

/// "Agregar" en la tarjeta del menú; si ya está en el carrito, muestra la
/// cantidad con − y +. Necesita un [CartViewModel] arriba en el árbol.
///
/// Con [closed] (sucursal cerrada) o [offline] (menú desde caché sin red) no
/// deja agregar: el pedido fallaría o usaría precios sin revalidar (UX-15).
/// Si ya había cantidad, solo deja quitar.
class AddToCartButton extends StatelessWidget {
  const AddToCartButton({
    required this.product,
    this.closed = false,
    this.offline = false,
    super.key,
  });

  final CartProduct product;
  final bool closed;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final quantity = context.select<CartViewModel, int>(
      (vm) => vm.state.cart.quantityOf(product.id),
    );
    final busy = context.select<CartViewModel, bool>(
      (vm) => vm.state.isSubmitting,
    );
    final viewModel = context.read<CartViewModel>();
    if (quantity == 0 && closed) {
      // El motivo va como tooltip: se lee con el lector de pantalla y se ve
      // al mantener presionado.
      return Tooltip(
        message: context.l10n.cartAddClosedHint,
        child: FilledButton.tonalIcon(
          key: Key('add_to_cart_${product.id}'),
          onPressed: null,
          icon: const Icon(Icons.schedule_outlined, size: 18),
          label: Text(context.l10n.cartAddClosed),
        ),
      );
    }
    if (quantity == 0 && offline) {
      return Tooltip(
        message: context.l10n.cartAddOfflineHint,
        child: FilledButton.tonalIcon(
          key: Key('add_to_cart_${product.id}'),
          onPressed: null,
          icon: const Icon(Icons.cloud_off_outlined, size: 18),
          label: Text(context.l10n.cartAddOffline),
        ),
      );
    }
    if (quantity == 0) {
      return FilledButton.tonalIcon(
        key: Key('add_to_cart_${product.id}'),
        onPressed: busy ? null : () => viewModel.add(product),
        icon: const Icon(Icons.add_shopping_cart, size: 18),
        label: Text(context.l10n.cartAdd),
      );
    }
    return QuantityStepper(
      productName: product.nombre,
      quantity: quantity,
      onRemove: busy
          ? null
          : () => removeWithUndo(context, viewModel, product, quantity),
      onDecrease: busy
          ? null
          : () => viewModel.setQuantity(product, quantity - 1),
      onIncrease: busy || closed || offline || quantity >= Cart.topeDe(product)
          ? null
          : () => viewModel.add(product),
    );
  }
}
