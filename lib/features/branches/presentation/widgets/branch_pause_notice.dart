import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/shared/widgets/clock_time.dart';

/// «No recibe pedidos hasta las 13:40 · Falta de gas»: el aviso de que el
/// local pausó los pedidos en línea (RF-100); `null` si no está en pausa en
/// [now].
String? branchPauseText(BuildContext context, Branch branch, DateTime now) {
  final until = branch.pausadaHasta;
  if (until == null || !branch.isPausedAt(now)) return null;
  final text = context.l10n.branchPausedUntil(clockTime(context, until));
  return switch (branch.motivoPausa) {
    final reason? => '$text · $reason',
    null => text,
  };
}

/// Aviso visible de la pausa de pedidos de un local. No ocupa espacio si el
/// local no está en pausa.
class BranchPauseNotice extends StatelessWidget {
  const BranchPauseNotice({required this.branch, this.now, super.key});

  final Branch branch;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final text = branchPauseText(context, branch, now ?? DateTime.now());
    if (text == null) return const SizedBox.shrink();
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        key: Key('branch_pause_${branch.id}'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: colors.warningMuted,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.pause_circle_outline, size: 18, color: colors.warning),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
