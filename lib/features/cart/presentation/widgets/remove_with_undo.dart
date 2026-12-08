import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Quita [product] del carrito y avisa con «Deshacer», que devuelve la
/// cantidad que había. Lo usan la papelera del menú y la del carrito.
void removeWithUndo(
  BuildContext context,
  CartViewModel viewModel,
  CartProduct product,
  int quantity,
) {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final note = viewModel.state.cart.noteOf(product.id);
  viewModel.remove(product.id);
  messenger
    ..hideCurrentSnackBar()
    ..showAppSnackBar(
      content: Text(l10n.cartItemRemoved(product.nombre)),
      action: SnackBarAction(
        label: l10n.undo,
        onPressed: () {
          viewModel.setQuantity(product, quantity);
          if (note != null) viewModel.setNote(product.id, note);
        },
      ),
    );
}
