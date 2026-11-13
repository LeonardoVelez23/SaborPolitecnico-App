import 'package:flutter/material.dart';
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

/// Recuperar contraseña con un código enviado al correo (RF-05).
class RecoverPasswordView extends StatefulWidget {
  const RecoverPasswordView({super.key});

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

  @override
  void dispose() {
    for (final c in [_email, _otp, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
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
    appBar: AppBar(title: const Text('Recuperar contraseña')),
    body: SafeArea(
      child: BlocBuilder<RecoverPasswordViewModel, RecoverPasswordState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            if (state.errorMessage case final message?) ...[
              ErrorBanner(message: message),
              const SizedBox(height: 16),
            ],
            if (state.infoMessage case final message?) ...[
              InfoBanner(message: message),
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
      'Escribe el correo de tu cuenta y te enviaremos un código para crear '
      'una contraseña nueva.',
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: context.colors.textSecondary),
    ),
    const SizedBox(height: 20),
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
        validator: Validators.email,
        decoration: const InputDecoration(
          labelText: 'Correo electrónico',
          prefixIcon: Icon(Icons.mail_outline),
        ),
      ),
    ),
    const SizedBox(height: 24),
    BusyButton(
      key: const Key('recover_send'),
      label: 'Enviar código',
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
              'Código enviado a ${state.email}',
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
            child: const Text('Cambiar correo'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Form(
        key: _codeForm,
        child: Column(
          children: [
            TextFormField(
              key: const Key('recover_otp'),
              controller: _otp,
              enabled: enabled,
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofillHints: const [AutofillHints.oneTimeCode],
              textInputAction: TextInputAction.next,
              validator: Validators.otp,
              decoration: const InputDecoration(
                labelText: 'Código de 6 dígitos',
                prefixIcon: Icon(Icons.pin_outlined),
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            PasswordField(
              key: const Key('recover_password'),
              controller: _password,
              label: 'Contraseña nueva',
              enabled: enabled,
              helperText: Validators.passwordPolicy,
              validator: Validators.password,
            ),
            const SizedBox(height: 16),
            PasswordField(
              key: const Key('recover_confirm'),
              controller: _confirm,
              label: 'Confirmar contraseña',
              enabled: enabled,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _reset(),
              validator: (v) => Validators.confirmPassword(v, _password.text),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      BusyButton(
        key: const Key('recover_reset'),
        label: 'Cambiar contraseña',
        busy: state.isLoading,
        onPressed: _reset,
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: enabled ? viewModel.resendCode : null,
        child: const Text('Reenviar código'),
      ),
    ];
  }

  List<Widget> _doneStep(BuildContext context) => [
    const SizedBox(height: 24),
    Icon(Icons.check_circle_outline, size: 64, color: context.colors.success),
    const SizedBox(height: 16),
    Text(
      'Tu contraseña se cambió',
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
    ),
    const SizedBox(height: 8),
    const Text(
      'Ya puedes iniciar sesión con tu contraseña nueva.',
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 24),
    FilledButton(
      key: const Key('recover_back_to_login'),
      onPressed: () => context.pop(),
      child: const Text('Iniciar sesión'),
    ),
  ];
}
