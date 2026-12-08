import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/favorites/favorites_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';
import 'package:sabor_politecnico/shared/widgets/favorite_button.dart';

/// Botón de corazón conectado a [FavoritesViewModel] para un producto del menú.
class ProductFavoriteButton extends StatelessWidget {
  const ProductFavoriteButton({
    required this.productId,
    this.elevated = false,
    super.key,
  });

  final int productId;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesViewModel, bool>(
      (vm) => vm.state.isProductFavorite(productId),
    );
    return FavoriteButton(
      isFavorite: isFavorite,
      elevated: elevated,
      onPressed: () => toggleProductFavoriteWithUndo(
        context,
        context.read<FavoritesViewModel>(),
        productId,
      ),
    );
  }
}

/// Botón de corazón conectado a [FavoritesViewModel] para una sucursal.
class BranchFavoriteButton extends StatelessWidget {
  const BranchFavoriteButton({required this.branchId, super.key});

  final int branchId;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesViewModel, bool>(
      (vm) => vm.state.isBranchFavorite(branchId),
    );
    return FavoriteButton(
      isFavorite: isFavorite,
      onPressed: () => toggleBranchFavoriteWithUndo(
        context,
        context.read<FavoritesViewModel>(),
        branchId,
      ),
    );
  }
}

/// Alterna un producto en favoritos y muestra un SnackBar corto con «Deshacer».
void toggleProductFavoriteWithUndo(
  BuildContext context,
  FavoritesViewModel viewModel,
  int productId,
) {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final added = !viewModel.state.isProductFavorite(productId);
  unawaited(viewModel.setProductFavorite(productId, favorite: added));
  messenger.showAppSnackBar(
    content: Text(added ? l10n.favoriteAdded : l10n.favoriteRemoved),
    action: SnackBarAction(
      label: l10n.undo,
      onPressed: () =>
          unawaited(viewModel.setProductFavorite(productId, favorite: !added)),
    ),
  );
}

/// Alterna una sucursal en favoritos y muestra un SnackBar corto con «Deshacer».
void toggleBranchFavoriteWithUndo(
  BuildContext context,
  FavoritesViewModel viewModel,
  int branchId,
) {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final added = !viewModel.state.isBranchFavorite(branchId);
  unawaited(viewModel.setBranchFavorite(branchId, favorite: added));
  messenger.showAppSnackBar(
    content: Text(added ? l10n.favoriteAdded : l10n.favoriteRemoved),
    action: SnackBarAction(
      label: l10n.undo,
      onPressed: () =>
          unawaited(viewModel.setBranchFavorite(branchId, favorite: !added)),
    ),
  );
}
