import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_orders_list.dart';

/// Pedidos abiertos de una mesa y "Nueva ronda" (RF-56, RF-59).
class TableDetailView extends StatelessWidget {
  const TableDetailView({
    required this.tableId,
    required this.tableName,
    required this.onNewRound,
    super.key,
  });

  final int tableId;
  final String tableName;
  final VoidCallback onNewRound;

  @override
  Widget build(BuildContext context) {
    final role = context.read<StaffOrdersViewModel>().actor.role;
    return Scaffold(
      appBar: AppBar(title: Text(tableName)),
      floatingActionButton: role.canTakeOrders
          ? FloatingActionButton.extended(
              key: const Key('table_new_round'),
              onPressed: onNewRound,
              icon: const Icon(Icons.add),
              label: Text(context.l10n.staffNewRound),
            )
          : null,
      body: StaffOrdersList(
        select: (state) => StaffRules.tableOrders(
          state.orders,
          tableId,
          paymentsKnown: state.paymentsKnown,
        ),
        emptyIcon: Icons.table_restaurant_outlined,
        emptyTitle: context.l10n.staffTableEmpty,
        bottomPadding: 96,
      ),
    );
  }
}
