import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_card.dart';
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_grid_card.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Menú de una sucursal (RF-12, RF-38): categorías y productos.
class MenuView extends StatelessWidget {
  const MenuView({
    this.productAction,
    this.title,
    this.notice,
    this.header,
    super.key,
  });

  /// Control de cada producto para pedirlo. Lo arma `app/router`, que une el
  /// menú con el carrito (los features no se importan entre sí).
  final Widget Function(Product product)? productAction;

  /// Título de la barra (la sucursal y cómo cambiarla); por defecto "Menú".
  final Widget? title;

  /// Aviso sobre la lista (p. ej. la sucursal está cerrada).
  final String? notice;

  /// Avisos generales sobre la lista (los de Remote Config); los arma
  /// `app/router`.
  final Widget? header;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: title ?? Text(context.l10n.navMenu)),
    body: BlocConsumer<MenuViewModel, MenuState>(
      listenWhen: (previous, current) =>
          current.status == MenuStatus.ready &&
          current.error != null &&
          previous.error != current.error,
      listener: (context, state) => ScaffoldMessenger.of(
        context,
      ).showAppSnackBar(content: Text(context.l10n.failure(state.error!))),
      builder: (context, state) {
        final viewModel = context.read<MenuViewModel>();
        return switch (state.status) {
          MenuStatus.loading => const LoadingView(),
          MenuStatus.failure => MessageView.error(
            failure: state.error,
            onRetry: viewModel.load,
          ),
          MenuStatus.ready when state.products.isEmpty => RefreshIndicator(
            onRefresh: viewModel.load,
            child: RefreshableMessageView(
              child: MessageView(
                icon: Icons.no_food_outlined,
                title: context.l10n.menuEmptyTitle,
                message: context.l10n.menuEmptyMessage,
              ),
            ),
          ),
          MenuStatus.ready => Column(
            children: [
              if (header case final widget?)
                Padding(
                  padding: context.centered(
                    const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  ),
                  child: widget,
                ),
              if (notice case final text?)
                Padding(
                  padding: context.centered(
                    const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  ),
                  child: InfoBanner(message: text),
                ),
              _CategoryChips(state: state),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: viewModel.load,
                  child: state.visibleProducts.isEmpty
                      // Categoría sin productos: decirlo y ofrecer todo el
                      // menú, en vez de una lista en blanco (UX-08).
                      ? ListView(
                          children: [
                            const SizedBox(height: 48),
                            MessageView(
                              key: const Key('menu_category_empty'),
                              icon: Icons.filter_alt_off_outlined,
                              title: context.l10n.menuCategoryEmptyTitle,
                              message: context.l10n.menuCategoryEmptyMessage,
                              actionLabel: context.l10n.menuShowAll,
                              onAction: () => viewModel.selectCategory(null),
                            ),
                          ],
                        )
                      : _ProductsList(
                          products: state.visibleProducts,
                          productAction: productAction,
                        ),
                ),
              ),
            ],
          ),
        };
      },
    ),
  );
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.state});

  final MenuState state;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<MenuViewModel>();
    // Sin alto fijo: la fila crece con la letra (×2 recortaba los chips).
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: context.centered(
        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Row(
        children: [
          _chip(
            label: context.l10n.menuAll,
            selected: state.selectedCategoryId == null,
            onSelected: () => viewModel.selectCategory(null),
          ),
          for (final category in state.categories)
            _chip(
              label: category.nombre,
              selected: state.selectedCategoryId == category.id,
              onSelected: () => viewModel.selectCategory(category.id),
            ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    ),
  );
}

/// Productos en cuadrícula (foto grande) o, con pantalla angosta o letra
/// grande, en lista. Las columnas dependen del ancho: 2 en teléfono, hasta 4
/// en tableta u horizontal.
class _ProductsList extends StatelessWidget {
  const _ProductsList({required this.products, this.productAction});

  final List<Product> products;
  final Widget Function(Product product)? productAction;

  /// Ancho de pantalla desde el que se usa la cuadrícula.
  static const double minGridScreenWidth = 361;

  /// Escala de letra desde la que se vuelve a la lista: con más, el botón
  /// de la tarjeta ya no cabe a 48 dp en una columna de teléfono.
  static const double maxGridTextScale = 1.3;

  /// Ancho aproximado de cada columna.
  static const double cellExtent = 200;
  static const double gap = 12;

  static bool useGrid(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= minGridScreenWidth &&
      MediaQuery.textScalerOf(context).scale(14) / 14 < maxGridTextScale;

  static int columnsFor(double contentWidth) =>
      ((contentWidth + gap) / (cellExtent + gap)).ceil().clamp(2, 4);

  @override
  Widget build(BuildContext context) {
    final padding = context.centered(const EdgeInsets.fromLTRB(16, 8, 16, 24));
    if (!useGrid(context)) {
      return ListView.separated(
        key: const Key('menu_products'),
        padding: padding,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) => ProductCard(
          key: ValueKey('product_card_${products[i].id}'),
          product: products[i],
          action: productAction?.call(products[i]),
        ),
      );
    }
    final contentWidth = MediaQuery.sizeOf(context).width - padding.horizontal;
    final columns = columnsFor(contentWidth);
    final cellWidth = (contentWidth - gap * (columns - 1)) / columns;
    final imageSize = cellWidth - ProductGridCard.padding * 2;
    final rows = (products.length / columns).ceil();
    return ListView.separated(
      key: const Key('menu_products'),
      padding: padding,
      itemCount: rows,
      separatorBuilder: (_, _) => const SizedBox(height: gap),
      // Cada fila toma el alto de su tarjeta más alta: sin alto fijo, nada
      // se corta aunque un nombre ocupe dos líneas.
      itemBuilder: (context, row) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var col = 0; col < columns; col++) ...[
              if (col > 0) const SizedBox(width: gap),
              Expanded(
                child: switch (row * columns + col) {
                  final i when i < products.length => ProductGridCard(
                    product: products[i],
                    imageSize: imageSize,
                    action: productAction?.call(products[i]),
                  ),
                  _ => const SizedBox.shrink(),
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
