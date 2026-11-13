import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';

/// Perfil (RF-06). Por ahora: privacidad y datos, textos legales y cerrar
/// sesión.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.logout),
        content: Text(context.l10n.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            key: const Key('profile_logout_confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.logout),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && context.mounted) {
      await context.read<SessionCubit>().end();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.navProfile)),
    body: ListView(
      children: [
        _SectionTitle(context.l10n.profileYourAccount),
        ListTile(
          key: const Key('profile_privacy'),
          leading: const Icon(Icons.shield_outlined),
          title: Text(context.l10n.profilePrivacy),
          subtitle: Text(context.l10n.profilePrivacySubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.privacy),
        ),
        _SectionTitle(context.l10n.profileLegalInfo),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: Text(context.l10n.legalTerms),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.legalDocument('terminos')),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(context.l10n.legalPrivacy),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.legalDocument('privacidad')),
        ),
        const Divider(),
        ListTile(
          key: const Key('profile_logout'),
          leading: Icon(Icons.logout, color: context.colors.danger),
          title: Text(
            context.l10n.logout,
            style: TextStyle(color: context.colors.danger),
          ),
          onTap: () => _confirmLogout(context),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(color: context.colors.textMuted),
    ),
  );
}
