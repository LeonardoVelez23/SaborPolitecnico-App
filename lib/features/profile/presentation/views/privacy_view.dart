import 'package:sabor_politecnico/app/l10n/l10n.dart';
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
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Privacidad y datos (LOPDP): ver y descargar mis datos, y eliminar la
/// cuenta (exigido por Google Play y App Store).
class PrivacyView extends StatelessWidget {
  const PrivacyView({this.crashReports, this.hasPassword = true, super.key});

  /// `false` si la cuenta se creó con Google y no tiene contraseña: eliminar
  /// la cuenta se confirma volviendo a entrar con Google (RN-33).
  final bool hasPassword;

  /// Interruptor de los reportes de fallos (RN-37). Lo arma `app/router`.
  final Widget? crashReports;

  /// Fecha corta según el idioma (13/11/2026 en español, 11/13/2026 en
  /// inglés).
  static String formatDate(BuildContext context, DateTime d) =>
      MaterialLocalizations.of(context).formatCompactDate(d);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.profilePrivacy)),
    body: BlocConsumer<PrivacyViewModel, PrivacyState>(
      listenWhen: (a, b) =>
          a.deleteStatus != b.deleteStatus &&
          b.deleteStatus == DeleteStatus.deleted,
      listener: (context, _) => ScaffoldMessenger.of(
        context,
      ).showAppSnackBar(content: Text(context.l10n.privacyDeleted)),
      builder: (context, state) => switch (state.status) {
        PrivacyStatus.loading => const LoadingView(),
        PrivacyStatus.failure => MessageView.error(
          failure: state.error,
          onRetry: context.read<PrivacyViewModel>().load,
        ),
        PrivacyStatus.ready => _Content(
          data: state.data!,
          crashReports: crashReports,
          hasPassword: hasPassword,
        ),
      },
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content({
    required this.data,
    required this.hasPassword,
    this.crashReports,
  });

  final bool hasPassword;

  final MyData data;
  final Widget? crashReports;

  Future<void> _download(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        subject: context.l10n.privacyShareSubject,
        files: [
          XFile.fromData(
            utf8.encode(data.exportJson),
            mimeType: 'application/json',
          ),
        ],
        fileNameOverrides: const ['mis-datos-saborhub.json'],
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
      padding: context.centered(const EdgeInsets.fromLTRB(16, 16, 16, 32)),
      children: [
        Text(context.l10n.privacyDataHeader, style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              _row(context, context.l10n.privacyName, data.nombreCompleto),
              _row(
                context,
                context.l10n.privacyIdentification,
                data.identificacion,
              ),
              _row(context, context.l10n.privacyEmail, data.correo),
              _row(
                context,
                context.l10n.privacyPhone,
                data.telefono ?? context.l10n.privacyNotRegistered,
              ),
              // Dato obsoleto: solo se muestra si quedó guardado.
              if (data.tipoCliente case final tipo?)
                _row(context, context.l10n.privacyClientType, tipo),
              if (data.registradoEn case final fecha?)
                _row(
                  context,
                  context.l10n.privacyCreated,
                  PrivacyView.formatDate(context, fecha),
                ),
              _row(context, context.l10n.privacyOrders, '${data.pedidos}'),
              _row(
                context,
                context.l10n.privacyTerms,
                data.legalVersion == null
                    ? context.l10n.privacyNoRecord
                    : data.legalAceptadoEn == null
                    ? context.l10n.privacyTermsVersion(data.legalVersion!)
                    : context.l10n.privacyTermsVersionOn(
                        data.legalVersion!,
                        PrivacyView.formatDate(context, data.legalAceptadoEn!),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(context.l10n.privacyContact, style: muted),
        const SizedBox(height: 16),
        Builder(
          builder: (context) => OutlinedButton.icon(
            key: const Key('privacy_download'),
            onPressed: () => _download(context),
            icon: const Icon(Icons.download_outlined),
            label: Text(context.l10n.privacyDownload),
          ),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => context.push(AppRoutes.legalDocument('privacidad')),
          child: Text(context.l10n.privacyViewPolicy),
        ),
        if (crashReports case final toggle?) ...[
          const SizedBox(height: 8),
          Card(child: toggle),
        ],
        const Divider(height: 40),
        Text(
          context.l10n.privacyDeleteHeader,
          style: textTheme.titleMedium?.copyWith(color: context.colors.danger),
        ),
        const SizedBox(height: 8),
        Text(context.l10n.privacyDeleteExplain, style: muted),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('privacy_delete'),
          style: OutlinedButton.styleFrom(
            foregroundColor: context.colors.danger,
            side: BorderSide(color: context.colors.danger),
          ),
          onPressed: () => _confirmDelete(context),
          icon: const Icon(Icons.delete_forever_outlined),
          label: Text(context.l10n.privacyDeleteButton),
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
      builder: (_) => BlocProvider.value(
        value: viewModel,
        child: _DeleteDialog(hasPassword: hasPassword),
      ),
    );
  }
}

class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog({required this.hasPassword});

  final bool hasPassword;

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
          title: Text(context.l10n.privacyDeleteTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.hasPassword
                      ? context.l10n.privacyDeleteBody
                      : context.l10n.privacyDeleteBodyGoogle,
                ),
                const SizedBox(height: 16),
                if (state.deleteError case final failure?) ...[
                  ErrorBanner(message: context.l10n.failure(failure)),
                  const SizedBox(height: 12),
                ],
                if (widget.hasPassword)
                  PasswordField(
                    key: const Key('privacy_delete_password'),
                    controller: _password,
                    label: context.l10n.password,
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
              child: Text(context.l10n.cancel),
            ),
            BusyButton(
              key: const Key('privacy_delete_confirm'),
              label: widget.hasPassword
                  ? context.l10n.delete
                  : context.l10n.privacyDeleteWithGoogle,
              busy: state.isDeleting,
              onPressed: widget.hasPassword
                  ? () => context.read<PrivacyViewModel>().deleteAccount(
                      _password.text,
                    )
                  : context.read<PrivacyViewModel>().deleteAccountWithProvider,
            ),
          ],
        ),
      );
}
