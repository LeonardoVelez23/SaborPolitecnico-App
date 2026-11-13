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
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres cerrar tu sesión en este dispositivo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('profile_logout_confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar sesión'),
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
    appBar: AppBar(title: const Text('Perfil')),
    body: ListView(
      children: [
        const _SectionTitle('Tu cuenta'),
        ListTile(
          key: const Key('profile_privacy'),
          leading: const Icon(Icons.shield_outlined),
          title: const Text('Privacidad y datos'),
          subtitle: const Text('Descargar mis datos o eliminar la cuenta'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.privacy),
        ),
        const _SectionTitle('Información legal'),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: const Text('Términos y condiciones'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.legalDocument('terminos')),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Política de protección de datos'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.legalDocument('privacidad')),
        ),
        const Divider(),
        ListTile(
          key: const Key('profile_logout'),
          leading: Icon(Icons.logout, color: context.colors.danger),
          title: Text(
            'Cerrar sesión',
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
