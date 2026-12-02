import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/entrance.dart';
import 'package:sabor_politecnico/shared/widgets/saborhub_logo.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/password_field.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Iniciar sesión con correo o identificación y contraseña, o con huella
/// o rostro si está activado en el teléfono (RF-02).
class LoginView extends StatefulWidget {
  const LoginView({this.sessionExpired = false, this.social, super.key});

  /// La sesión anterior venció (tiempo o inactividad): se avisa arriba.
  final bool sessionExpired;

  /// Separador "o" y "Continuar con Google" (RF-49); lo arma el router.
  final Widget? social;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<LoginViewModel>().submit(
      identifier: _identifierController.text,
      password: _passwordController.text,
    );
  }

  void _submitBiometric() => context.read<LoginViewModel>().submitBiometric(
    reason: context.l10n.biometricLoginReason,
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final viewModel = context.read<LoginViewModel>();

    return Scaffold(
      body: SafeArea(
        child: MultiBlocListener(
          listeners: [
            // Avisa al administrador de contraseñas que guarde lo escrito.
            BlocListener<LoginViewModel, LoginState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status &&
                  current.status == LoginStatus.success,
              listener: (context, state) => TextInput.finishAutofillContext(),
            ),
          ],
          child: BlocBuilder<LoginViewModel, LoginState>(
            builder: (context, state) {
              final enabled = !state.isLoading;
              return Center(
                child: SingleChildScrollView(
                  padding: context.centered(
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    maxWidth: ContentWidth.form,
                  ),
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Semantics(
                              label: context.l10n.appTitle,
                              image: true,
                              child: const ExcludeSemantics(
                                child: SaborHubLogo(
                                  heroTag: SaborHubLogo.symbolHeroTag,
                                ),
                              ),
                            ),
                          ),
                          // El resto entra cuando el símbolo llega del splash.
                          Entrance(
                            delay: 0.35,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 32),
                                Text(
                                  context.l10n.loginWelcome,
                                  style: textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  context.l10n.loginSubtitle,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: context.colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                if (widget.sessionExpired &&
                                    state.error == null) ...[
                                  InfoBanner(
                                    key: const Key('login_session_expired'),
                                    message: context.l10n.loginSessionExpired,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                if (state.error case final failure?) ...[
                                  ErrorBanner(
                                    key: const Key('login_error'),
                                    message: context.l10n.failure(failure),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                TextFormField(
                                  key: const Key('login_identifier'),
                                  controller: _identifierController,
                                  enabled: enabled,
                                  // Acepta correo o cédula: teclado de texto normal.
                                  keyboardType: TextInputType.text,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  autofillHints: const [
                                    AutofillHints.username,
                                    AutofillHints.email,
                                  ],
                                  onChanged: (_) => viewModel.clearError(),
                                  validator: (value) => context.l10n.validation(
                                    Validators.required(
                                      value,
                                      MessageCode.enterLoginIdentifier,
                                    ),
                                  ),
                                  decoration: InputDecoration(
                                    labelText: context.l10n.loginIdentifier,
                                    hintText: context.l10n.loginIdentifierHint,
                                    prefixIcon: const Icon(
                                      Icons.person_outline,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                PasswordField(
                                  key: const Key('login_password'),
                                  controller: _passwordController,
                                  label: context.l10n.password,
                                  enabled: enabled,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.password],
                                  onChanged: (_) => viewModel.clearError(),
                                  onSubmitted: (_) => _submit(),
                                  // La contraseña no se recorta: solo se exige.
                                  validator: (value) => context.l10n.validation(
                                    (value ?? '').isEmpty
                                        ? MessageCode.enterLoginPassword
                                        : null,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    key: const Key('login_forgot'),
                                    onPressed: enabled
                                        ? () => context.push(
                                            AppRoutes.recoverPassword,
                                          )
                                        : null,
                                    child: Text(context.l10n.loginForgot),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                BusyButton(
                                  key: const Key('login_submit'),
                                  label: context.l10n.login,
                                  busy: state.isLoading,
                                  onPressed: _submit,
                                ),
                                if (state.biometricEnabled) ...[
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    key: const Key('login_biometric'),
                                    onPressed: enabled
                                        ? _submitBiometric
                                        : null,
                                    icon: Icon(
                                      state.biometricFace
                                          ? Icons.face_outlined
                                          : Icons.fingerprint,
                                    ),
                                    label: Text(context.l10n.loginBiometric),
                                  ),
                                ],
                                if (widget.social case final social?) ...[
                                  const SizedBox(height: 20),
                                  social,
                                ],
                                const SizedBox(height: 16),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      context.l10n.loginNoAccount,
                                      style: textTheme.bodyMedium,
                                    ),
                                    TextButton(
                                      key: const Key('login_register'),
                                      onPressed: enabled
                                          ? () =>
                                                context.push(AppRoutes.register)
                                          : null,
                                      child: Text(context.l10n.createAccount),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
