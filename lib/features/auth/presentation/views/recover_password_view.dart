import 'dart:async';

import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/password_field.dart';
import 'package:sabor_politecnico/shared/widgets/field_label.dart';
import 'package:sabor_politecnico/shared/widgets/password_requirements.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Recuperar contraseña con un código enviado al correo (RF-05).
class RecoverPasswordView extends StatefulWidget {
  const RecoverPasswordView({super.key});

  /// Espera antes de poder reenviar el código (UX-14).
  static const resendCooldown = 60;

  @override
  State<RecoverPasswordView> createState() => _RecoverPasswordViewState();
}

class _RecoverPasswordViewState extends State<RecoverPasswordView> {
  final _emailForm = GlobalKey<FormState>();
  final _codeForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  Timer? _cooldown;
  int _resendIn = 0;

  @override
  void dispose() {
    _cooldown?.cancel();
    for (final c in [_email, _otp, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Cuenta regresiva de "Reenviar código": evita pedir códigos seguidos.
  void _startCooldown() {
    _cooldown?.cancel();
    setState(() => _resendIn = RecoverPasswordView.resendCooldown);
    _cooldown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _resendIn--);
      if (_resendIn <= 0) timer.cancel();
    });
  }

  void _resend() {
    context.read<RecoverPasswordViewModel>().resendCode();
    _startCooldown();
  }

  void _requestCode() {
    FocusScope.of(context).unfocus();
    if (!(_emailForm.currentState?.validate() ?? false)) return;
    context.read<RecoverPasswordViewModel>().requestCode(_email.text);
  }

  void _reset() {
    FocusScope.of(context).unfocus();
    if (!(_codeForm.currentState?.validate() ?? false)) return;
    context.read<RecoverPasswordViewModel>().resetPassword(
      otp: _otp.text,
      newPassword: _password.text,
      confirmPassword: _confirm.text,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.recoverTitle)),
    body: SafeArea(
      child: BlocConsumer<RecoverPasswordViewModel, RecoverPasswordState>(
        listenWhen: (a, b) =>
            a.step != RecoverStep.code && b.step == RecoverStep.code,
        listener: (context, state) => _startCooldown(),
        builder: (context, state) => ListView(
          padding: context.centered(
            const EdgeInsets.fromLTRB(24, 16, 24, 32),
            maxWidth: ContentWidth.form,
          ),
          children: [
            if (state.error case final failure?) ...[
              ErrorBanner(message: context.l10n.failure(failure)),
              const SizedBox(height: 16),
            ],
            if (state.codeSent) ...[
              InfoBanner(message: context.l10n.recoverCodeSent),
              const SizedBox(height: 16),
            ],
            ...switch (state.step) {
              RecoverStep.email => _emailStep(context, state),
              RecoverStep.code => _codeStep(context, state),
              RecoverStep.done => _doneStep(context),
            },
          ],
        ),
      ),
    ),
  );

  List<Widget> _emailStep(BuildContext context, RecoverPasswordState state) => [
    Text(
      context.l10n.recoverIntro,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: context.colors.textSecondary),
    ),
    const SizedBox(height: 12),
    const RequiredFieldsLegend(),
    const SizedBox(height: 12),
    Form(
      key: _emailForm,
      child: TextFormField(
        key: const Key('recover_email'),
        controller: _email,
        enabled: !state.isLoading,
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        autofillHints: const [AutofillHints.email],
        textInputAction: TextInputAction.send,
        onFieldSubmitted: (_) => _requestCode(),
        validator: (v) => context.l10n.validation(Validators.email(v)),
        decoration: InputDecoration(
          label: FieldLabel(context.l10n.email, isRequired: true),
          prefixIcon: const Icon(Icons.mail_outline),
        ),
      ),
    ),
    const SizedBox(height: 24),
    BusyButton(
      key: const Key('recover_send'),
      label: context.l10n.recoverSendCode,
      busy: state.isLoading,
      onPressed: _requestCode,
    ),
  ];

  List<Widget> _codeStep(BuildContext context, RecoverPasswordState state) {
    final viewModel = context.read<RecoverPasswordViewModel>();
    final enabled = !state.isLoading;
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.recoverCodeSentTo(state.email),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          TextButton(
            onPressed: enabled
                ? () {
                    _otp.clear();
                    viewModel.changeEmail();
                  }
                : null,
            child: Text(context.l10n.recoverChangeEmail),
          ),
        ],
      ),
      const SizedBox(height: 12),
      const RequiredFieldsLegend(),
      const SizedBox(height: 12),
      Form(
        key: _codeForm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('recover_otp'),
              controller: _otp,
              enabled: enabled,
              keyboardType: TextInputType.number,
              maxLength: 6,
              // Pegar "123-456" o "123 456" deja solo los dígitos (UX-14).
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofillHints: const [AutofillHints.oneTimeCode],
              textInputAction: TextInputAction.next,
              validator: (v) => context.l10n.validation(Validators.otp(v)),
              decoration: InputDecoration(
                label: FieldLabel(
                  context.l10n.recoverCodeLabel,
                  isRequired: true,
                ),
                prefixIcon: const Icon(Icons.pin_outlined),
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            PasswordField(
              key: const Key('recover_password'),
              controller: _password,
              label: context.l10n.recoverNewPassword,
              enabled: enabled,
              isRequired: true,
              validator: (v) => context.l10n.validation(newPasswordError(v)),
            ),
            const SizedBox(height: 8),
            PasswordRequirements(password: _password, confirmation: _confirm),
            const SizedBox(height: 16),
            PasswordField(
              key: const Key('recover_confirm'),
              controller: _confirm,
              label: context.l10n.confirmPassword,
              enabled: enabled,
              isRequired: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _reset(),
              validator: (v) => context.l10n.validation(
                Validators.confirmPassword(v, _password.text),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      BusyButton(
        key: const Key('recover_reset'),
        label: context.l10n.recoverChangePassword,
        busy: state.isLoading,
        onPressed: _reset,
      ),
      const SizedBox(height: 8),
      TextButton(
        key: const Key('recover_resend'),
        onPressed: enabled && _resendIn == 0 ? _resend : null,
        child: Text(
          _resendIn > 0
              ? context.l10n.recoverResendIn(_resendIn)
              : context.l10n.recoverResend,
        ),
      ),
    ];
  }

  List<Widget> _doneStep(BuildContext context) => [
    const SizedBox(height: 24),
    Icon(Icons.check_circle_outline, size: 64, color: context.colors.success),
    const SizedBox(height: 16),
    Text(
      context.l10n.recoverDoneTitle,
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
    ),
    const SizedBox(height: 8),
    Text(context.l10n.recoverDoneMessage, textAlign: TextAlign.center),
    const SizedBox(height: 24),
    FilledButton(
      key: const Key('recover_back_to_login'),
      onPressed: () => context.pop(),
      child: Text(context.l10n.login),
    ),
  ];
}
