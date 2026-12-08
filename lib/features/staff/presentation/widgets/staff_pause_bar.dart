import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/pause_sheet.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';
import 'package:sabor_politecnico/shared/widgets/clock_time.dart';

/// Abre la hoja de pausa y pausa los pedidos. El error lo muestra la
/// [StaffPauseBar] de la misma pantalla.
Future<void> startPause(BuildContext context) async {
  final viewModel = context.read<BranchPauseViewModel>();
  final choice = await showPauseSheet(context);
  if (choice == null) return;
  await viewModel.pauseOrders(choice.minutes, reason: choice.reason);
}

/// «Pedidos pausados hasta 13:40» con «Reanudar», o —si no hay pausa y
/// [showPauseButton]— el botón «Pausar pedidos». Con pausa vigente no ocupa
/// espacio si no hay nada que mostrar.
class StaffPauseBar extends StatelessWidget {
  const StaffPauseBar({this.showPauseButton = false, super.key});

  /// Muestra el botón «Pausar pedidos» cuando no hay pausa.
  final bool showPauseButton;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<BranchPauseViewModel, BranchPauseState>(
        listenWhen: (a, b) =>
            b.actionFailure != null && a.actionFailure != b.actionFailure,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showAppSnackBar(
            content: Text(context.l10n.failure(state.actionFailure!)),
          );
          context.read<BranchPauseViewModel>().clearActionFailure();
        },
        builder: (context, state) {
          final until = state.pause.until;
          if (state.isPaused && until != null) {
            return _PausedBanner(
              until: until,
              reason: state.pause.reason,
              busy: state.busy,
            );
          }
          if (!showPauseButton) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                key: const Key('staff_pause_orders'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: state.busy ? null : () => startPause(context),
                icon: const Icon(Icons.pause_circle_outline),
                label: Text(context.l10n.staffPauseAction),
              ),
            ),
          );
        },
      );
}

class _PausedBanner extends StatelessWidget {
  const _PausedBanner({required this.until, required this.busy, this.reason});

  final DateTime until;
  final String? reason;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final text = l10n.staffPausedBanner(clockTime(context, until));
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('staff_paused_banner'),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          color: colors.warningMuted,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.warning),
        ),
        child: Row(
          children: [
            Icon(Icons.pause_circle_outline, color: colors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (reason case final reason?)
                    Text(
                      reason,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            TextButton(
              key: const Key('staff_pause_resume'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: busy
                  ? null
                  : () => context.read<BranchPauseViewModel>().resumeOrders(),
              child: Text(l10n.staffPauseResume),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ícono «Pausar pedidos» para la barra de una pantalla; desaparece mientras
/// los pedidos están pausados (el aviso trae «Reanudar»).
class PauseOrdersAction extends StatelessWidget {
  const PauseOrdersAction({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<BranchPauseViewModel, BranchPauseState>(
        builder: (context, state) => state.isPaused
            ? const SizedBox.shrink()
            : IconButton(
                key: const Key('staff_pause_action'),
                tooltip: context.l10n.staffPauseAction,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: state.busy ? null : () => startPause(context),
                icon: const Icon(Icons.pause_circle_outline),
              ),
      );
}
