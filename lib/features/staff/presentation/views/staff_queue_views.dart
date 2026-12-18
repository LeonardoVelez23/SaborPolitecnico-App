import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_orders_list.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_pause_bar.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Tablero de caja (RF-59): pedidos en curso y entregados sin cobrar.
class StaffBoardView extends StatelessWidget {
  const StaffBoardView({this.pauseControls = false, super.key});

  /// Muestra el aviso de pausa y el ícono «Pausar pedidos» (RF-100); exige un
  /// `BranchPauseViewModel` arriba en el árbol.
  final bool pauseControls;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.staffBoardTitle),
      actions: [if (pauseControls) const PauseOrdersAction()],
    ),
    body: _WithPauseBar(
      enabled: pauseControls,
      child: StaffOrdersList(
        select: (state) => StaffRules.cashierBoard(state.orders),
        emptyIcon: Icons.receipt_long_outlined,
        emptyTitle: context.l10n.staffBoardEmpty,
      ),
    ),
  );
}

/// Cola de cocina (RF-58).
class KitchenView extends StatelessWidget {
  const KitchenView({this.pauseControls = false, super.key});

  /// Muestra el aviso de pausa y el ícono «Pausar pedidos» (RF-100); exige un
  /// `BranchPauseViewModel` arriba en el árbol.
  final bool pauseControls;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.staffKitchenTitle),
      actions: [if (pauseControls) const PauseOrdersAction()],
    ),
    body: _WithPauseBar(
      enabled: pauseControls,
      child: StaffOrdersList(
        select: (state) => StaffRules.kitchenQueue(state.orders),
        emptyIcon: Icons.soup_kitchen_outlined,
        emptyTitle: context.l10n.staffKitchenEmpty,
      ),
    ),
  );
}

/// Aviso de pausa de pedidos sobre una lista (solo si [enabled]).
class _WithPauseBar extends StatelessWidget {
  const _WithPauseBar({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Column(
      children: [
        Padding(
          padding: context.centered(const EdgeInsets.fromLTRB(16, 8, 16, 0)),
          child: const StaffPauseBar(),
        ),
        Expanded(child: child),
      ],
    );
  }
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
