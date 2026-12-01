import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_card.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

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
      listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.failure(state.error!))),
      ),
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
                      : ListView.separated(
                          key: const Key('menu_products'),
                          padding: context.centered(
                            const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          ),
                          itemCount: state.visibleProducts.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, i) {
                            final product = state.visibleProducts[i];
                            return ProductCard(
                              product: product,
                              action: productAction?.call(product),
                            );
                          },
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
