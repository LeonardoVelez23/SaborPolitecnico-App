import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/coordinators/menu_cart_mapper.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/shell/favorite_actions.dart';
import 'package:sabor_politecnico/core/favorites/favorites_viewmodel.dart';
import 'package:sabor_politecnico/features/app_update/presentation/viewmodels/update_notice_viewmodel.dart';
import 'package:sabor_politecnico/features/app_update/presentation/widgets/open_store.dart';
import 'package:sabor_politecnico/features/app_update/presentation/widgets/remote_notices.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/branches_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_pause_notice.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_title.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/add_to_cart_button.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/views/menu_view.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Menú de la sucursal elegida; sin sucursal, la lista para elegirla.
class BranchMenuView extends StatefulWidget {
  const BranchMenuView({
    required this.onChooseBranch,
    required this.onOpenBranches,
    required this.createUpdateNotice,
    required this.notice,
    required this.openStore,
    super.key,
  });

  final Future<bool> Function(BuildContext context, Branch branch)
  onChooseBranch;
  final VoidCallback onOpenBranches;
  final UpdateNoticeViewModel Function() createUpdateNotice;
  final String? Function() notice;
  final OpenStore openStore;

  @override
  State<BranchMenuView> createState() => _BranchMenuViewState();
}

class _BranchMenuViewState extends State<BranchMenuView> {
  @override
  void initState() {
    super.initState();
    final branch = context.read<BranchViewModel>().state.selected;
    if (branch != null) {
      unawaited(context.read<MenuViewModel>().showBranch(branch.id));
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<BranchViewModel, BranchState>(
        listenWhen: (a, b) => a.selected?.id != b.selected?.id,
        listener: (context, state) {
          if (state.selected case final branch?) {
            unawaited(context.read<MenuViewModel>().showBranch(branch.id));
          }
        },
        builder: (context, state) {
          final branch = state.selected;
          if (branch == null) {
            return switch (state.status) {
              BranchStatus.loading => const Scaffold(body: LoadingView()),
              _ => BranchesView(
                onSelected: (branch) => widget.onChooseBranch(context, branch),
              ),
            };
          }
          final offline = context.select<MenuViewModel, bool>(
            (vm) => vm.state.fromOfflineCache,
          );
          final favoriteProductIds = context
              .select<FavoritesViewModel, Set<int>>(
                (vm) => vm.state.productIds,
              );
          return MenuView(
            title: BranchTitle(branch: branch, onTap: widget.onOpenBranches),
            notice: !branch.abierta
                ? context.l10n.branchClosedNotice
                : branchPauseText(context, branch, DateTime.now()) ??
                      (offline ? context.l10n.menuOfflineNotice : null),
            header: BlocProvider(
              create: (_) => widget.createUpdateNotice()..load(),
              child: RemoteNotices(
                notice: widget.notice(),
                open: widget.openStore,
              ),
            ),
            favoriteProductIds: favoriteProductIds,
            favoriteAction: (product, {overImage = false}) =>
                ProductFavoriteButton(
                  key: Key('product_favorite_${product.id}'),
                  productId: product.id,
                  elevated: overImage,
                ),
            productAction: (product) => AddToCartButton(
              product: toCartProduct(product),
              closed: !branch.abierta,
              offline: offline,
            ),
          );
        },
      );
}
