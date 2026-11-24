import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_orders_list.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Tablero de caja (RF-59): pedidos en curso y entregados sin cobrar.
class StaffBoardView extends StatelessWidget {
  const StaffBoardView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.staffBoardTitle)),
    body: StaffOrdersList(
      select: (state) => StaffRules.cashierBoard(state.orders),
      emptyIcon: Icons.receipt_long_outlined,
      emptyTitle: context.l10n.staffBoardEmpty,
    ),
  );
}

/// Cola de cocina (RF-58).
class KitchenView extends StatelessWidget {
  const KitchenView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.staffKitchenTitle)),
    body: StaffOrdersList(
      select: (state) => StaffRules.kitchenQueue(state.orders),
      emptyIcon: Icons.soup_kitchen_outlined,
      emptyTitle: context.l10n.staffKitchenEmpty,
    ),
  );
}

/// Pedidos listos para servir (RF-57).
class ReadyView extends StatelessWidget {
  const ReadyView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.staffReadyTitle)),
    body: StaffOrdersList(
      select: (state) => StaffRules.readyQueue(state.orders),
      emptyIcon: Icons.room_service_outlined,
      emptyTitle: context.l10n.staffReadyEmpty,
    ),
  );
}

/// Aviso para el personal sin sucursal asignada.
class NoBranchView extends StatelessWidget {
  const NoBranchView({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: MessageView(
      icon: Icons.storefront_outlined,
      title: context.l10n.staffNoBranchTitle,
      message: context.l10n.staffNoBranchMessage,
    ),
  );
}
