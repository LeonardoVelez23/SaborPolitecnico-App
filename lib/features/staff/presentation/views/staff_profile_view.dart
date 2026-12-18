import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/new_order_sound_tile.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_labels.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Perfil del personal: quién es, su rol y su sucursal, y cerrar sesión.
class StaffProfileView extends StatelessWidget {
  const StaffProfileView({
    this.showSoundSwitch = false,
    this.delayAlertsTile,
    this.beforeLogout,
    super.key,
  });

  /// «Avisos de pedidos demorados» (RF-102); lo arma el router porque
  /// `staff` no conoce el feature de notificaciones. `null` si el rol no los
  /// recibe.
  final Widget? delayAlertsTile;

  /// Con el JWT aún válido: el servidor deja de avisar a este teléfono.
  final Future<void> Function()? beforeLogout;

  /// Muestra «Sonido de pedidos nuevos» (cocina y caja, RF-101); exige un
  /// `NewOrderSoundViewModel` arriba en el árbol.
  final bool showSoundSwitch;

  Future<void> _logout(BuildContext context) async {
    final session = context.read<SessionCubit>();
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.logout),
        content: Text(l10n.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('staff_logout_confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await beforeLogout?.call();
      await session.end();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final user = context.read<SessionCubit>().user;
    final role = StaffRole.of(user?.rol, cargo: user?.cargo);
    final name = user?.nombre ?? '';
    final initials = name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: context.centered(const EdgeInsets.all(24)),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: context.colors.accentMuted,
              child: Text(initials, style: textTheme.headlineSmall),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (role != null)
            Text(
              context.staffRoleLabel(role),
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge,
            ),
          const SizedBox(height: 4),
          Text(
            switch ((role?.scope, user?.sucursalId)) {
              (StaffScope.platform, _) => l10n.staffScopePlatform,
              (StaffScope.restaurant, _) => l10n.staffScopeRestaurant,
              (_, final int id) => l10n.staffBranch(id),
              _ => l10n.staffNoBranchTitle,
            },
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            (role?.managesFromWeb ?? false)
                ? l10n.staffProfileHintManagement
                : l10n.staffProfileHint,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          if (showSoundSwitch) ...[const NewOrderSoundTile(), const Divider()],
          if (delayAlertsTile case final tile?) ...[tile, const Divider()],
          ListTile(
            key: const Key('staff_logout'),
            leading: Icon(Icons.logout, color: context.colors.danger),
            title: Text(
              l10n.logout,
              style: TextStyle(color: context.colors.danger),
            ),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
