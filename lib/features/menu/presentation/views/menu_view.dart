import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_card.dart';
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_grid_card.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Menú de una sucursal (RF-12, RF-38): buscador local, categorías, favoritos
/// del teléfono y productos.
class MenuView extends StatefulWidget {
  const MenuView({
    this.productAction,
    this.favoriteAction,
    this.favoriteProductIds = const <int>{},
    this.title,
    this.notice,
    this.header,
    super.key,
  });

  /// Control de cada producto para pedirlo. Lo arma `app/shell`, que une el
  /// menú con el carrito (los features no se importan entre sí).
  final Widget Function(Product product)? productAction;

  /// Botón de favorito por producto. [overImage] indica si va sobre la foto
  /// (cuadrícula) o sobre la tarjeta (lista).
  final Widget Function(Product product, {bool overImage})? favoriteAction;

  /// IDs de productos marcados como favoritos en el dispositivo.
  final Set<int> favoriteProductIds;

  /// Título de la barra (la sucursal y cómo cambiarla); por defecto "Menú".
  final Widget? title;

  /// Aviso sobre la lista (p. ej. la sucursal está cerrada).
  final String? notice;

  /// Avisos generales sobre la lista (los de Remote Config); los arma
  /// `app/shell`.
  final Widget? header;

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<MenuViewModel>().state.query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<MenuViewModel>().clearQuery();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: widget.title ?? Text(context.l10n.navMenu)),
    body: MultiBlocListener(
      listeners: [
        BlocListener<MenuViewModel, MenuState>(
          listenWhen: (previous, current) =>
              current.status == MenuStatus.ready &&
              current.error != null &&
              previous.error != current.error,
          listener: (context, state) => ScaffoldMessenger.of(
            context,
          ).showAppSnackBar(content: Text(context.l10n.failure(state.error!))),
        ),
        BlocListener<MenuViewModel, MenuState>(
          listenWhen: (previous, current) => previous.query != current.query,
          listener: (context, state) {
            if (_searchController.text != state.query) {
              _searchController.value = TextEditingValue(
                text: state.query,
                selection: TextSelection.collapsed(offset: state.query.length),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<MenuViewModel, MenuState>(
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
            MenuStatus.ready => _buildReady(context, state, viewModel),
          };
        },
      ),
    ),
  );

  Widget _buildReady(
    BuildContext context,
    MenuState state,
    MenuViewModel viewModel,
  ) {
    final visible = state.visibleProductsFor(widget.favoriteProductIds);
    return Column(
      children: [
        if (widget.header case final headerWidget?)
          Padding(
            padding: context.centered(const EdgeInsets.fromLTRB(16, 8, 16, 0)),
            child: headerWidget,
          ),
        if (widget.notice case final text?)
          Padding(
            padding: context.centered(const EdgeInsets.fromLTRB(16, 8, 16, 0)),
            child: InfoBanner(message: text),
          ),
        Padding(
          padding: context.centered(const EdgeInsets.fromLTRB(16, 8, 16, 0)),
          child: _MenuSearchField(
            controller: _searchController,
            hasQuery: state.query.isNotEmpty,
            onChanged: viewModel.setQuery,
            onClear: _clearSearch,
          ),
        ),
        _CategoryChips(state: state),
        Expanded(
          child: RefreshIndicator(
            onRefresh: viewModel.load,
            child: visible.isEmpty
                ? RefreshableMessageView(
                    child: _buildEmptyState(context, state, viewModel),
                  )
                : _ProductsList(
                    products: visible,
                    productAction: widget.productAction,
                    favoriteAction: widget.favoriteAction,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    MenuState state,
    MenuViewModel viewModel,
  ) {
    final l10n = context.l10n;
    if (state.onlyFavorites && !state.hasQuery) {
      return MessageView(
        key: const Key('menu_favorites_empty'),
        icon: Icons.favorite_border,
        title: l10n.menuFavoritesEmptyTitle,
        message: l10n.menuFavoritesEmptyMessage,
        actionLabel: l10n.menuShowAll,
        onAction: () => viewModel.selectCategory(null),
      );
    }
    if (state.hasQuery && state.queryMatchedProducts.isNotEmpty) {
      return MessageView(
        key: const Key('menu_search_other_categories_empty'),
        icon: Icons.search_off,
        title: l10n.menuSearchEmptyTitle(state.query.trim()),
        message: l10n.menuSearchOtherCategoriesMessage,
        actionLabel: l10n.menuSearchAllCategories,
        onAction: () => viewModel.selectCategory(null),
      );
    }
    if (state.hasQuery) {
      return MessageView(
        key: const Key('menu_search_empty'),
        icon: Icons.search_off,
        title: l10n.menuSearchEmptyTitle(state.query.trim()),
        message: l10n.menuSearchEmptyMessage,
        actionLabel: l10n.menuSearchClear,
        onAction: _clearSearch,
      );
    }
    // Categoría sin productos: decirlo y ofrecer todo el menú (UX-08).
    return MessageView(
      key: const Key('menu_category_empty'),
      icon: Icons.filter_alt_off_outlined,
      title: l10n.menuCategoryEmptyTitle,
      message: l10n.menuCategoryEmptyMessage,
      actionLabel: l10n.menuShowAll,
      onAction: () => viewModel.selectCategory(null),
    );
  }
}

class _MenuSearchField extends StatelessWidget {
  const _MenuSearchField({
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextField(
      key: const Key('menu_search_field'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: l10n.menuSearchLabel,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: !hasQuery
            ? null
            : IconButton(
                key: const Key('menu_search_clear'),
                onPressed: onClear,
                tooltip: l10n.menuSearchClear,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.close),
              ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.state});

  final MenuState state;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<MenuViewModel>();
    final colors = context.colors;
    final l10n = context.l10n;
    // Sin alto fijo: la fila crece con la letra (×2 recortaba los chips).
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: context.centered(
        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              key: const Key('menu_chip_favorites'),
              avatar: Icon(
                state.onlyFavorites ? Icons.favorite : Icons.favorite_border,
                size: 18,
                color: state.onlyFavorites
                    ? colors.highlight
                    : colors.textSecondary,
              ),
              label: Text(l10n.favoritesChip),
              selected: state.onlyFavorites,
              showCheckmark: false,
              onSelected: (_) => viewModel.selectFavorites(),
            ),
          ),
          _chip(
            key: const Key('menu_chip_all'),
            label: l10n.menuAll,
            selected: !state.onlyFavorites && state.selectedCategoryId == null,
            onSelected: () => viewModel.selectCategory(null),
          ),
          for (final category in state.categories)
            _chip(
              key: Key('menu_chip_category_${category.id}'),
              label: category.nombre,
              selected:
                  !state.onlyFavorites &&
                  state.selectedCategoryId == category.id,
              onSelected: () => viewModel.selectCategory(category.id),
            ),
        ],
      ),
    );
  }

  Widget _chip({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      key: key,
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
  const _ProductsList({
    required this.products,
    this.productAction,
    this.favoriteAction,
  });

  final List<Product> products;
  final Widget Function(Product product)? productAction;
  final Widget Function(Product product, {bool overImage})? favoriteAction;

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
          favoriteButton: favoriteAction?.call(products[i], overImage: false),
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
                    favoriteButton: favoriteAction?.call(
                      products[i],
                      overImage: true,
                    ),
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
