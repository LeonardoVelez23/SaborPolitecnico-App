import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/restaurant_status.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/restaurant_status_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/restaurant_status_viewmodel.dart';

/// Pone [child] bajo el aviso de restaurante suspendido (si lo hay). Persistente
/// y sin botón de cerrar; [child] queda sin el margen superior del sistema
/// cuando el aviso ya lo cubre.
///
/// Con [showMembership] (admin de restaurante o de sucursal) y sin
/// suspensión, avisa si la membresía vence pronto o ya venció; no bloquea.
class RestaurantSuspendedGate extends StatelessWidget {
  const RestaurantSuspendedGate({
    required this.child,
    this.showMembership = false,
    super.key,
  });

  final Widget child;
  final bool showMembership;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RestaurantStatusViewModel, RestaurantStatusState>(
        builder: (context, state) {
          final status = state.status;
          if (status == null) return child;
          final Widget banner;
          if (status.suspendido) {
            banner = RestaurantSuspendedBanner(status: status);
          } else if (showMembership &&
              status.membershipNotice != MembershipNotice.none) {
            banner = MembershipNoticeBanner(status: status);
          } else {
            return child;
          }
          return Column(
            children: [
              SafeArea(bottom: false, child: banner),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: child,
                ),
              ),
            ],
          );
        },
      );
}

/// Aviso fijo: el restaurante está suspendido y los clientes no pueden pedir.
class RestaurantSuspendedBanner extends StatelessWidget {
  const RestaurantSuspendedBanner({required this.status, super.key});

  final RestaurantStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = Theme.of(context).textTheme.bodyMedium;
    final since = status.suspendidoEn;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.4;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('restaurant_suspended_banner'),
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: maxHeight),
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.dangerMuted,
          border: Border.all(color: colors.danger),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Icon(Icons.block, color: colors.danger)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.staffSuspendedTitle,
                      style: text?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (status.motivo != null)
                      Text(
                        l10n.staffSuspendedReason(status.motivo!),
                        style: text?.copyWith(color: colors.textPrimary),
                      ),
                    if (since != null)
                      Text(
                        l10n.staffSuspendedSince(
                          MaterialLocalizations.of(
                            context,
                          ).formatCompactDate(since),
                        ),
                        style: text?.copyWith(color: colors.textSecondary),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Aviso informativo, no bloqueante: la membresía vence pronto o ya venció.
class MembershipNoticeBanner extends StatelessWidget {
  const MembershipNoticeBanner({required this.status, super.key});

  final RestaurantStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final day = status.membershipEndsOn;
    final date = day == null
        ? ''
        : MaterialLocalizations.of(context).formatCompactDate(day);
    final expired = status.membershipNotice == MembershipNotice.expired;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('membership_notice_banner'),
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.infoMuted,
          border: Border.all(color: colors.info),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(Icons.info_outline, color: colors.info),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                expired
                    ? l10n.staffMembershipExpired(date)
                    : l10n.staffMembershipExpiring(date),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
