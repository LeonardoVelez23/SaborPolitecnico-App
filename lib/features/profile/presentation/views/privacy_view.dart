import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/my_data.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/password_field.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:share_plus/share_plus.dart';

/// Privacidad y datos (LOPDP): ver y descargar mis datos, y eliminar la
/// cuenta (exigido por Google Play y App Store).
class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  static String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Privacidad y datos')),
    body: BlocConsumer<PrivacyViewModel, PrivacyState>(
      listenWhen: (a, b) =>
          a.deleteStatus != b.deleteStatus &&
          b.deleteStatus == DeleteStatus.deleted,
      listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tu cuenta y tus datos personales se eliminaron.'),
        ),
      ),
      builder: (context, state) => switch (state.status) {
        PrivacyStatus.loading => const LoadingView(),
        PrivacyStatus.failure => MessageView.error(
          message: state.errorMessage ?? '',
          onRetry: context.read<PrivacyViewModel>().load,
        ),
        PrivacyStatus.ready => _Content(data: state.data!),
      },
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content({required this.data});

  final MyData data;

  Future<void> _download(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        subject: 'Mis datos de Sabor Politécnico',
        files: [
          XFile.fromData(
            utf8.encode(data.exportJson),
            mimeType: 'application/json',
          ),
        ],
        fileNameOverrides: const ['mis-datos-sabor-politecnico.json'],
        // En iPad el menú de compartir necesita un punto de origen.
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(
      color: context.colors.textSecondary,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text('Datos que guardamos de ti', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              _row(context, 'Nombre', data.nombreCompleto),
              _row(context, 'Identificación', data.identificacion),
              _row(context, 'Correo', data.correo),
              _row(context, 'Teléfono', data.telefono ?? 'No registrado'),
              _row(context, 'Tipo de cliente', data.tipoCliente),
              if (data.registradoEn case final fecha?)
                _row(context, 'Cuenta creada', PrivacyView.formatDate(fecha)),
              _row(context, 'Pedidos registrados', '${data.pedidos}'),
              _row(
                context,
                'Términos aceptados',
                data.legalVersion == null
                    ? 'Sin registro'
                    : 'Versión ${data.legalVersion}'
                          '${data.legalAceptadoEn == null ? '' : ', el ${PrivacyView.formatDate(data.legalAceptadoEn!)}'}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Para corregir algún dato o ejercer otro de tus derechos, '
          'escríbenos (ver la política de protección de datos).',
          style: muted,
        ),
        const SizedBox(height: 16),
        Builder(
          builder: (context) => OutlinedButton.icon(
            key: const Key('privacy_download'),
            onPressed: () => _download(context),
            icon: const Icon(Icons.download_outlined),
            label: const Text('Descargar mis datos'),
          ),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => context.push(AppRoutes.legalDocument('privacidad')),
          child: const Text('Ver política de protección de datos'),
        ),
        const Divider(height: 40),
        Text(
          'Eliminar cuenta',
          style: textTheme.titleMedium?.copyWith(color: context.colors.danger),
        ),
        const SizedBox(height: 8),
        Text(
          'Se borran tu identificación, nombres, correo, teléfono y '
          'contraseña, y no podrás volver a entrar con esta cuenta. Tus '
          'pedidos se conservan sin datos que te identifiquen. No se puede '
          'deshacer.',
          style: muted,
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('privacy_delete'),
          style: OutlinedButton.styleFrom(
            foregroundColor: context.colors.danger,
            side: BorderSide(color: context.colors.danger),
          ),
          onPressed: () => _confirmDelete(context),
          icon: const Icon(Icons.delete_forever_outlined),
          label: const Text('Eliminar mi cuenta'),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String label, String value) => ListTile(
    dense: true,
    title: Text(label, style: TextStyle(color: context.colors.textMuted)),
    subtitle: Text(
      value,
      style: TextStyle(color: context.colors.textPrimary, fontSize: 15),
    ),
  );

  Future<void> _confirmDelete(BuildContext context) {
    final viewModel = context.read<PrivacyViewModel>()..resetDelete();
    return showDialog<void>(
      context: context,
      builder: (_) =>
          BlocProvider.value(value: viewModel, child: const _DeleteDialog()),
    );
  }
}

class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog();

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<PrivacyViewModel, PrivacyState>(
        listenWhen: (a, b) => b.deleteStatus == DeleteStatus.deleted,
        listener: (context, _) => Navigator.of(context).pop(),
        builder: (context, state) => AlertDialog(
          title: const Text('¿Eliminar tu cuenta?'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Esta acción no se puede deshacer. Escribe tu contraseña '
                  'para confirmar.',
                ),
                const SizedBox(height: 16),
                if (state.deleteError case final message?) ...[
                  ErrorBanner(message: message),
                  const SizedBox(height: 12),
                ],
                PasswordField(
                  key: const Key('privacy_delete_password'),
                  controller: _password,
                  label: 'Contraseña',
                  enabled: !state.isDeleting,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: state.isDeleting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            BusyButton(
              key: const Key('privacy_delete_confirm'),
              label: 'Eliminar',
              busy: state.isDeleting,
              onPressed: () => context.read<PrivacyViewModel>().deleteAccount(
                _password.text,
              ),
            ),
          ],
        ),
      );
}
