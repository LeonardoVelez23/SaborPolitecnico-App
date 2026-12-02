import 'dart:async';

import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';

/// Pantallas principales con la barra de navegación inferior.
/// Cada pestaña conserva su estado y su historial al cambiar de pestaña.
/// Al volver a la pestaña Menú se revalida el catálogo silenciosamente.
class MainShell extends StatefulWidget {
  const MainShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const int _menuTabIndex = 1;

  late int _lastIndex = widget.navigationShell.currentIndex;
  int? _lastMenuBranchId;

  @override
  void didUpdateWidget(MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIndex = widget.navigationShell.currentIndex;
    if (nextIndex == _lastIndex) return;
    final menu = context.read<MenuViewModel>();
    if (_lastIndex == _menuTabIndex) {
      _lastMenuBranchId = menu.branchId;
    }
    if (nextIndex == _menuTabIndex) {
      final selectedId = context.read<BranchViewModel>().state.selected?.id;
      if (selectedId != null &&
          menu.branchId == selectedId &&
          _lastMenuBranchId == selectedId) {
        unawaited(menu.reloadSilently());
      }
      _lastMenuBranchId = selectedId;
    }
    _lastIndex = nextIndex;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: widget.navigationShell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: widget.navigationShell.currentIndex,
      // Tocar la pestaña activa vuelve a su pantalla inicial.
      onDestinationSelected: (index) => widget.navigationShell.goBranch(
        index,
        initialLocation: index == widget.navigationShell.currentIndex,
      ),
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.location_on_outlined),
          selectedIcon: const Icon(Icons.location_on),
          label: context.l10n.navLocations,
        ),
        NavigationDestination(
          icon: const Icon(Icons.restaurant_menu_outlined),
          selectedIcon: const Icon(Icons.restaurant_menu),
          label: context.l10n.navMenu,
        ),
        NavigationDestination(
          icon: const _CartIcon(Icons.shopping_cart_outlined),
          selectedIcon: const _CartIcon(Icons.shopping_cart),
          label: context.l10n.navCart,
        ),
        NavigationDestination(
          icon: const Icon(Icons.receipt_long_outlined),
          selectedIcon: const Icon(Icons.receipt_long),
          label: context.l10n.navOrdersTab,
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: context.l10n.navProfile,
        ),
      ],
    ),
  );
}

/// Ícono del carrito con la cantidad de unidades.
class _CartIcon extends StatelessWidget {
  const _CartIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartViewModel, int>(
      (vm) => vm.state.cart.unidades,
    );
    return Badge.count(
      key: const Key('cart_badge'),
      count: count,
      isLabelVisible: count > 0,
      child: Icon(icon),
    );
  }
}
