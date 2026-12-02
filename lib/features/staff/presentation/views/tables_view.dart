import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Mesas de la sucursal con su ocupación y lo que falta cobrar (RF-56).
class TablesView extends StatelessWidget {
  const TablesView({required this.onOpen, super.key});

  final ValueChanged<DiningTable> onOpen;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<TablesViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.staffTablesTitle)),
      body: BlocBuilder<TablesViewModel, TablesState>(
        builder: (context, state) => switch (state.status) {
          TablesStatus.loading => const LoadingView(),
          TablesStatus.failure => MessageView.error(
            failure: state.failure,
            onRetry: viewModel.load,
          ),
          TablesStatus.ready => RefreshIndicator(
            onRefresh: viewModel.load,
            child: state.tables.isEmpty
                ? RefreshableMessageView(
                    child: MessageView(
                      icon: Icons.table_restaurant_outlined,
                      title: context.l10n.staffTablesEmpty,
                      message: context.l10n.staffTablesEmptyHint,
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = 12.0;
                      final padding = context.centered(
                        const EdgeInsets.all(16),
                      );
                      final width = constraints.maxWidth - padding.horizontal;
                      final columns = (width / 200).floor().clamp(1, 6);
                      final tileWidth =
                          (width - spacing * (columns - 1)) / columns;
                      // Alto libre: con letra grande la tarjeta crece.
                      return ListView(
                        padding: padding,
                        children: [
                          Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              for (final table in state.tables)
                                SizedBox(
                                  width: tileWidth,
                                  child: _TableTile(
                                    table: table,
                                    onTap: () => onOpen(table),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
          ),
        },
      ),
    );
  }
}

class _TableTile extends StatelessWidget {
  const _TableTile({required this.table, required this.onTap});

  final DiningTable table;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final busy = table.ocupada;
    return Card(
      key: Key('table_${table.id}'),
      color: busy ? context.colors.warningMuted : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                table.nombre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              // Ícono además del color para el estado (UX-29).
              Row(
                children: [
                  Icon(
                    busy
                        ? Icons.event_seat_outlined
                        : Icons.check_circle_outline,
                    size: 18,
                    color: busy
                        ? context.colors.textPrimary
                        : context.colors.success,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      busy ? l10n.staffTableBusy : l10n.staffTableFree,
                      style: textTheme.labelLarge?.copyWith(
                        color: busy
                            ? context.colors.textPrimary
                            : context.colors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (busy) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.staffTableOpenOrders(table.pedidosAbiertos),
                  style: textTheme.bodySmall,
                ),
                Text(
                  l10n.staffTablePending(formatMoney(table.totalPendiente)),
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
