import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/change_password_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/change_password_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/password_field.dart';
import 'package:sabor_politecnico/shared/widgets/field_label.dart';
import 'package:sabor_politecnico/shared/widgets/password_requirements.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Cambiar la contraseña con el código enviado al correo (RF-06).
class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({
    required this.correo,
    this.onReloadEmail,
    this.hasPassword = true,
    this.onDone,
    super.key,
  });

  /// `false` si la cuenta se creó con Google sin contraseña: la pantalla es
  /// "Crear contraseña" (el mismo código por correo la fija, RN-33).
  final bool hasPassword;

  /// Tras guardarla (p. ej. recargar el perfil, que ya tiene contraseña).
  final VoidCallback? onDone;

  /// Correo de la cuenta (a donde llega el código).
  final String correo;

  /// Recarga el perfil cuando no se conoce el correo.
  final VoidCallback? onReloadEmail;

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _otp.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _change() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ChangePasswordViewModel>().change(
      otp: _otp.text,
      newPassword: _password.text,
      confirmPassword: _confirm.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.hasPassword
              ? l10n.profileChangePassword
              : l10n.profileCreatePassword,
        ),
      ),
      body: BlocConsumer<ChangePasswordViewModel, ChangePasswordState>(
        listenWhen: (a, b) => b.status == ChangePasswordStatus.done,
        listener: (context, _) {
          ScaffoldMessenger.of(context).showAppSnackBar(
            content: Text(
              widget.hasPassword
                  ? l10n.profilePasswordChanged
                  : l10n.profilePasswordCreated,
            ),
          );
          widget.onDone?.call();
          Navigator.of(context).maybePop();
        },
        builder: (context, state) {
          final viewModel = context.read<ChangePasswordViewModel>();
          final enabled = !state.isBusy;
          return ListView(
            padding: context.centered(
              const EdgeInsets.fromLTRB(16, 16, 16, 32),
              maxWidth: ContentWidth.form,
            ),
            children: [
              if (state.error case final failure?) ...[
                ErrorBanner(message: l10n.failure(failure)),
                const SizedBox(height: 16),
              ],
              if (widget.correo.trim().isEmpty) ...[
                MessageView(
                  key: const Key('password_no_email'),
                  icon: Icons.mark_email_unread_outlined,
                  title: l10n.loadError,
                  message: l10n.passwordNoEmail,
                  actionLabel: l10n.retry,
                  onAction: widget.onReloadEmail,
                ),
              ] else if (!state.codeSent) ...[
                Text(l10n.profilePasswordIntro(widget.correo)),
                const SizedBox(height: 24),
                BusyButton(
                  key: const Key('password_send_code'),
                  label: l10n.recoverSendCode,
                  busy: state.status == ChangePasswordStatus.sendingCode,
                  onPressed: () => viewModel.sendCode(widget.correo),
                ),
              ] else ...[
                InfoBanner(message: l10n.recoverCodeSentTo(widget.correo)),
                const SizedBox(height: 16),
                const RequiredFieldsLegend(),
                const SizedBox(height: 12),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        key: const Key('password_otp'),
                        controller: _otp,
                        enabled: enabled,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => l10n.validation(Validators.otp(v)),
                        decoration: InputDecoration(
                          label: FieldLabel(
                            l10n.recoverCodeLabel,
                            isRequired: true,
                          ),
                          prefixIcon: const Icon(Icons.pin_outlined),
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 8),
                      PasswordField(
                        key: const Key('password_new'),
                        controller: _password,
                        label: l10n.recoverNewPassword,
                        enabled: enabled,
                        isRequired: true,
                        validator: (v) => l10n.validation(newPasswordError(v)),
                      ),
                      const SizedBox(height: 8),
                      PasswordRequirements(
                        password: _password,
                        confirmation: _confirm,
                      ),
                      const SizedBox(height: 16),
                      PasswordField(
                        key: const Key('password_confirm'),
                        controller: _confirm,
                        label: l10n.confirmPassword,
                        enabled: enabled,
                        isRequired: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _change(),
                        validator: (v) => l10n.validation(
                          Validators.confirmPassword(v, _password.text),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                BusyButton(
                  key: const Key('password_change'),
                  label: widget.hasPassword
                      ? l10n.recoverChangePassword
                      : l10n.profileCreatePassword,
                  busy: state.status == ChangePasswordStatus.changing,
                  onPressed: _change,
                ),
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('password_resend'),
                  onPressed: enabled
                      ? () => viewModel.sendCode(widget.correo)
                      : null,
                  child: state.status == ChangePasswordStatus.resendingCode
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.recoverResend),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
