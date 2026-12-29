import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/restaurant_suspended_banner.dart';

/// Pantallas del personal con la barra inferior de su rol (RF-54). Las
/// ramas del shell siguen el orden de [StaffTab]; la barra muestra solo las
/// del rol.
class StaffShell extends StatelessWidget {
  const StaffShell({
    required this.navigationShell,
    required this.role,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final StaffRole role;

  @override
  Widget build(BuildContext context) {
    final tabs = role.tabs;
    final current = StaffTab.values[navigationShell.currentIndex];
    final selected = tabs.indexOf(current);
    return Scaffold(
      body: RestaurantSuspendedGate(
        showMembership: role.isRestaurantAdmin,
        child: navigationShell,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: (index) {
          final branch = tabs[index].index;
          navigationShell.goBranch(
            branch,
            initialLocation: branch == navigationShell.currentIndex,
          );
        },
        destinations: [for (final tab in tabs) _destination(context, tab)],
      ),
    );
  }

  NavigationDestination _destination(BuildContext context, StaffTab tab) {
    final l10n = context.l10n;
    final (icon, selectedIcon, label) = switch (tab) {
      StaffTab.pedidos => (
        Icons.receipt_long_outlined,
        Icons.receipt_long,
        l10n.staffNavOrders,
      ),
      StaffTab.cocina => (
        Icons.soup_kitchen_outlined,
        Icons.soup_kitchen,
        l10n.staffNavKitchen,
      ),
      StaffTab.listos => (
        Icons.room_service_outlined,
        Icons.room_service,
        l10n.staffNavReady,
      ),
      StaffTab.mesas => (
        Icons.table_restaurant_outlined,
        Icons.table_restaurant,
        l10n.staffNavTables,
      ),
      StaffTab.perfil => (Icons.person_outline, Icons.person, l10n.navProfile),
      StaffTab.restaurantes => (
        Icons.storefront_outlined,
        Icons.storefront,
        l10n.staffNavRestaurants,
      ),
      StaffTab.productos => (
        Icons.inventory_2_outlined,
        Icons.inventory_2,
        l10n.staffNavProducts,
      ),
      StaffTab.entregas => (
        Icons.delivery_dining_outlined,
        Icons.delivery_dining,
        l10n.staffNavDeliveries,
      ),
    };
    return NavigationDestination(
      key: Key('staff_tab_${tab.name}'),
      icon: Icon(icon),
      selectedIcon: Icon(selectedIcon),
      label: label,
    );
  }
}
