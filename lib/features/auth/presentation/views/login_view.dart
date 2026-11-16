import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/constants/app_assets.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';

class LoginView extends StatefulWidget {
  const LoginView({this.sessionExpired = false, super.key});

  /// La sesión anterior venció (tiempo o inactividad): se avisa arriba.
  final bool sessionExpired;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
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
    context.read<LoginViewModel>().submit(
      identifier: _identifierController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocBuilder<LoginViewModel, LoginState>(
                builder: (context, state) => AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Fondo blanco del logo (JPG): tarjeta blanca en oscuro.
                      Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.colors.logoBackground,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Image.asset(
                              AppAssets.logo,
                              height: 120,
                              semanticLabel: context.l10n.appTitle,
                            ),
                          ),
                        ),
                      ),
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
                      if (widget.sessionExpired && state.error == null) ...[
                        InfoBanner(
                          key: const Key('login_session_expired'),
                          message: context.l10n.loginSessionExpired,
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (state.error case final failure?) ...[
                        ErrorBanner(message: context.l10n.failure(failure)),
                        const SizedBox(height: 16),
                      ],
                      TextField(
                        key: const Key('login_identifier'),
                        controller: _identifierController,
                        enabled: !state.isLoading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: const [
                          AutofillHints.email,
                          AutofillHints.username,
                        ],
                        decoration: InputDecoration(
                          labelText: context.l10n.loginIdentifier,
                          hintText: 'nombre@espam.edu.ec',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('login_password'),
                        controller: _passwordController,
                        enabled: !state.isLoading,
                        obscureText: state.obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: context.l10n.password,
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: state.obscurePassword
                                ? context.l10n.showPassword
                                : context.l10n.hidePassword,
                            icon: Icon(
                              state.obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: context
                                .read<LoginViewModel>()
                                .togglePasswordVisibility,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          key: const Key('login_forgot'),
                          onPressed: state.isLoading
                              ? null
                              : () => context.push(AppRoutes.recoverPassword),
                          child: Text(context.l10n.loginForgot),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        key: const Key('login_submit'),
                        onPressed: state.isLoading ? null : _submit,
                        child: state.isLoading
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(context.l10n.login),
                      ),
                      if (state.biometricEnabled) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const Key('login_biometric'),
                          onPressed: state.isLoading
                              ? null
                              : () => context
                                    .read<LoginViewModel>()
                                    .submitBiometric(
                                      reason: context.l10n.biometricLoginReason,
                                    ),
                          icon: const Icon(Icons.fingerprint),
                          label: Text(context.l10n.loginBiometric),
                        ),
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
                            onPressed: state.isLoading
                                ? null
                                : () => context.push(AppRoutes.register),
                            child: Text(context.l10n.createAccount),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
